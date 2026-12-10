#!/usr/bin/env bash
set -euo pipefail
# Candidato para Keycloak 22.0.1. Ejecutar en mantenimiento, con realm ya importado.
# KC_ADMIN_TOKEN_FILE: token de instalación de vida corta, no de tpp-admin.
# KC_ADMIN_URL: base interna (por defecto http://keycloak:8080/auth).
# --apply exige KC_CONFIRM_APPLY=YES y KC_DIRECT_GRANTS_CHECKED=YES.
# --bootstrap-admin solo con --apply: KC_BOOTSTRAP_EMAIL y KC_BOOTSTRAP_PASSWORD_FILE.
# KC_GRANT_CANDIDATE_ROLES=YES permite aplicar únicamente los seis roles candidatos.
# No concede manage-realm ni realm-admin; la administración de roles queda bloqueada
# hasta certificar privilegios. Extraer el secreto de tpp-admin por canal administrativo seguro.
DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
python3 - "$DIR" "$@" <<'PY'
import json,os,sys,pathlib,urllib.request as u,urllib.error as e,urllib.parse as q
p=pathlib.Path(sys.argv[1]); args=sys.argv[2:]; apply='--apply' in args; boot='--bootstrap-admin' in args
if set(args)-{'--apply','--verify','--bootstrap-admin'} or (apply==('--verify' in args)) or (boot and not apply): sys.exit('Uso: --verify | --apply [--bootstrap-admin]')
if apply and (os.getenv('KC_CONFIRM_APPLY')!='YES' or os.getenv('KC_DIRECT_GRANTS_CHECKED')!='YES'): sys.exit('Aplicación bloqueada: confirmar mantenimiento y dependencias direct grants.')
realm=json.loads((p/'01-realm-export.json').read_text()); contract=json.loads((p/'05-oidc-contract.json').read_text()); catalog=json.loads((p/'02-permissions-catalog.json').read_text())
base=os.getenv('KC_ADMIN_URL','http://keycloak:8080/auth').rstrip('/')+'/admin/realms/tpp-realm'; token=pathlib.Path(os.environ['KC_ADMIN_TOKEN_FILE']).read_text().strip(); failures=[]
class NoRedirect(u.HTTPRedirectHandler):
 def redirect_request(self,*a,**k): return None
opener=u.build_opener(NoRedirect)
def req(method,path='',body=None):
 data=None if body is None else json.dumps(body).encode(); r=u.Request(base+path,data=data,method=method,headers={'Authorization':'Bearer '+token,'Content-Type':'application/json','Accept':'application/json'})
 try:
  with opener.open(r,timeout=15) as resp:
   b=resp.read(); return json.loads(b) if b else None
 except e.HTTPError as ex: raise RuntimeError(f'{method} {path.split("?")[0]}: HTTP {ex.code}') from None
 except e.URLError: raise RuntimeError(f'{method} {path.split("?")[0]}: conexión fallida; verificar estado antes de repetir') from None
def get(path=''): return req('GET',path)
def check(label,ok):
 if not ok: failures.append(label); print('DIFERENCIA:',label)
def update(path,desired,actual=None):
 actual=get(path) if actual is None else actual
 if any(actual.get(k)!=v for k,v in desired.items()):
  if apply: req('PUT',path,desired)
  else: check(path or 'realm',False)
def enc(x): return q.quote(x,safe='')
def client(name):
 rows=get('/clients?'+q.urlencode({'clientId':name})); found=[r for r in rows if r['clientId']==name]
 if len(found)!=1: raise RuntimeError('Cliente ausente o ambiguo: '+name+'; importar realm inicial primero')
 return found[0]
def ids(rows): return {r['id'] for r in rows}
def add_missing(path,desired):
 actual=get(path); missing=[r for r in desired if r['id'] not in ids(actual)]
 if missing:
  if apply: req('POST',path,missing)
  else: check(path,False)
def exact(path,desired):
 actual=get(path); extra=[r for r in actual if r['id'] not in ids(desired)]; missing=[r for r in desired if r['id'] not in ids(actual)]
 if extra or missing:
  if apply:
   if extra: req('DELETE',path,extra)
   if missing: req('POST',path,missing)
  else: check(path,False)
try:
 # No tocar sslRequired en despliegues remotos: este paquete solo admite entorno local.
 if os.getenv('KC_LOCAL_ONLY','')!='YES': sys.exit('Confirmar KC_LOCAL_ONLY=YES; plantilla HTTP exclusivamente local.')
 settings={k:v for k,v in realm.items() if k not in {'clients','roles','requiredActions','clientScopeMappings','realm'}}
 update('',settings)
 action=realm['requiredActions'][0]; update('/authentication/required-actions/UPDATE_PASSWORD',action)
 cs={c['clientId']:client(c['clientId']) for c in realm['clients']}
 for wanted in realm['clients']:
  c=cs[wanted['clientId']]; path='/clients/'+enc(c['id']); fields={k:v for k,v in wanted.items() if k not in {'protocolMappers','defaultClientScopes','optionalClientScopes','attributes'}}
  if 'attributes' in wanted:
   attributes={**c.get('attributes',{}),**wanted['attributes']};fields['attributes']=attributes
  update(path,fields,c)
  # Limitar scopes enlazados a los definidos para estos clientes administrados.
  allscopes={s['name']:s['id'] for s in get('/client-scopes')}
  for kind in ['default','optional']:
   target=set(wanted[kind+'ClientScopes']); linked={s['name']:s['id'] for s in get(path+'/'+kind+'-client-scopes')}
   for name in target-set(linked):
    if apply: req('PUT',path+'/'+kind+'-client-scopes/'+enc(allscopes[name]))
    else: check(wanted['clientId']+' scope '+name,False)
   for name in set(linked)-target:
    if apply: req('DELETE',path+'/'+kind+'-client-scopes/'+enc(linked[name]))
    else: check(wanted['clientId']+' scope extra '+name,False)
  for m in wanted.get('protocolMappers',[]):
   mp=path+'/protocol-mappers/models'; found=[x for x in get(mp) if x['name']==m['name']]
   if not found:
    if apply: req('POST',mp,m)
    else: check('audience mapper',False)
   elif len(found)==1: update(mp+'/'+enc(found[0]['id']),{**m,'id':found[0]['id']},found[0])
   else: raise RuntimeError('Mapper ambiguo')
 api='/clients/'+enc(cs['tpp-api']['id']); front='/clients/'+enc(cs['frontend-client']['id']); admin='/clients/'+enc(cs['tpp-admin']['id'])
 perms=[]
 for wanted in realm['roles']['client']['tpp-api']:
  path=api+'/roles/'+enc(wanted['name']); existing=[r for r in get(api+'/roles') if r['name']==wanted['name']]
  if not existing:
   if apply: req('POST',api+'/roles',wanted)
   else: check('permiso ausente '+wanted['name'],False); continue
  current=get(path); update(path,{**wanted,'id':current['id']},current); perms.append(get(path))
 if len(perms)!=len(catalog['permissions']): raise RuntimeError('Catálogo incompleto')
 exact(front+'/scope-mappings/clients/'+enc(cs['tpp-api']['id']),perms)
 # No conservar scopes directos de otros clientes o Realm Roles en frontend.
 mappings=get(front+'/scope-mappings'); check('scope realm inesperado',not mappings.get('realmMappings'))
 check('scope cliente inesperado',not(set((mappings.get('clientMappings') or {}).keys())-{'tpp-api'}))
 protected=get('/roles/administrador'); check('administrador funcional protegido',protected.get('attributes',{}).get('tpp.functional')==['true'] and protected.get('attributes',{}).get('tpp.protected')==['true'])
 exact('/roles-by-id/'+enc(protected['id'])+'/composites',perms)
 # No recrear ni restablecer otros roles, ni sus asignaciones.
 mgmt=client('realm-management'); mg='/clients/'+enc(mgmt['id']); candidate=[get(mg+'/roles/'+enc(n)) for n in contract['serviceAccount']['candidateRealmManagementRoles']]
 sa=get(admin+'/service-account-user'); sa_path='/users/'+enc(sa['id'])+'/role-mappings/clients/'+enc(mgmt['id']); scope_path=admin+'/scope-mappings/clients/'+enc(mgmt['id'])
 if apply and os.getenv('KC_GRANT_CANDIDATE_ROLES')=='YES': add_missing(sa_path,candidate); add_missing(scope_path,candidate)
 check('privilegios candidatos de service account',ids(candidate)<=ids(get(sa_path)) and ids(candidate)<=ids(get(scope_path)))
 check('privilegios adicionales requieren revisión',not(ids(get(sa_path))-ids(candidate)) and not(ids(get(scope_path))-ids(candidate)))
 if boot:
  email=os.environ['KC_BOOTSTRAP_EMAIL'].strip().lower(); pw=pathlib.Path(os.environ['KC_BOOTSTRAP_PASSWORD_FILE']).read_text().rstrip('\n'); matches=[x for x in get('/users?'+q.urlencode({'email':email,'exact':'true'})) if x.get('email','').lower()==email]
  if not matches:
   req('POST','/users',{'username':email,'email':email,'firstName':'Administrador','lastName':'TPP','enabled':False,'emailVerified':False,'credentials':[{'type':'password','value':pw,'temporary':True}],'requiredActions':['UPDATE_PASSWORD']})
   matches=[x for x in get('/users?'+q.urlencode({'email':email,'exact':'true'})) if x.get('email','').lower()==email]
   if len(matches)!=1: raise RuntimeError('Alta inicial no verificable')
   uid='/users/'+enc(matches[0]['id']); req('POST',uid+'/role-mappings/realm',[protected]); req('PUT',uid,{'enabled':True})
  elif len(matches)==1:
   uid='/users/'+enc(matches[0]['id']); check('administrador existente habilitado y asignado',matches[0].get('enabled') and protected['id'] in ids(get(uid+'/role-mappings/realm')))
  else: raise RuntimeError('Administrador ambiguo')
  del pw
 if failures: sys.exit('Configuración no conforme: '+str(len(failures))+' controles. No habilitar tráfico.')
 print('Configuración inspeccionada/aplicada. Repetir --verify después de aplicar. NO certifica pruebas KC ni administración de roles.')
except (RuntimeError,KeyError,ValueError) as ex:
 # No imprimir bodies, tokens, credenciales ni excepciones con payloads.
 sys.exit('Error de configuración: '+(str(ex) if isinstance(ex,RuntimeError) else type(ex).__name__))
PY
