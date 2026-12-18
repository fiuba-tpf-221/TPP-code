import { read } from './monitoringApi';
import { setTokenProvider, setUnauthorizedHandler } from './httpClient';

const reply = (status, body = {}) => async () => ({ ok: status < 400, status, json: async () => body });
const ACTIVITY = 'tpp.last-activity';

beforeEach(() => localStorage.clear());
afterEach(() => {
  setTokenProvider(null);
  setUnauthorizedHandler(null);
  delete global.fetch;
});

test('una respuesta 200 con token registra actividad válida', async () => {
  global.fetch = jest.fn(reply(200, { ok: true }));
  setTokenProvider(async () => 'tok');
  await expect(read('/status')).resolves.toEqual({ ok: true });
  expect(localStorage.getItem(ACTIVITY)).not.toBeNull();
});

test('un 401 con token notifica sesión inválida y no registra actividad', async () => {
  global.fetch = jest.fn(reply(401));
  const onUnauthorized = jest.fn();
  setUnauthorizedHandler(onUnauthorized);
  setTokenProvider(async () => 'tok');
  await expect(read('/status')).rejects.toThrow('Necesitás iniciar sesión');
  expect(onUnauthorized).toHaveBeenCalledTimes(1);
  expect(localStorage.getItem(ACTIVITY)).toBeNull();
});

test('un 403 con token informa falta de permiso sin cerrar sesión', async () => {
  global.fetch = jest.fn(reply(403));
  const onUnauthorized = jest.fn();
  setUnauthorizedHandler(onUnauthorized);
  setTokenProvider(async () => 'tok');
  await expect(read('/status')).rejects.toThrow('no tiene permiso');
  expect(onUnauthorized).not.toHaveBeenCalled();
});
