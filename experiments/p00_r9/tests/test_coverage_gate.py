import unittest

from coverage_gate import evaluate_gate, meets_threshold


class CoverageGateTests(unittest.TestCase):
    def test_exp_01_full(self) -> None:
        self.assertIs(meets_threshold(100, 100), True)

    def test_exp_02_threshold(self) -> None:
        self.assertIs(meets_threshold(95, 100), True)

    def test_exp_03_below(self) -> None:
        self.assertIs(meets_threshold(94, 100), False)

    def test_exp_04_fraction(self) -> None:
        self.assertIs(meets_threshold(949, 1000), False)

    def test_exp_05_zero(self) -> None:
        self.assertIs(meets_threshold(0, 1), False)

    def test_exp_06_empty(self) -> None:
        with self.assertRaises(ValueError):
            meets_threshold(0, 0)

    def test_exp_07_negative_covered(self) -> None:
        with self.assertRaises(ValueError):
            meets_threshold(-1, 10)

    def test_exp_07_negative_total(self) -> None:
        with self.assertRaises(ValueError):
            meets_threshold(0, -1)

    def test_exp_08_excess(self) -> None:
        with self.assertRaises(ValueError):
            meets_threshold(11, 10)

    def test_exp_09_bool_covered(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(True, 1)

    def test_exp_09_bool_total(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(0, False)

    def test_exp_09_float_covered(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(0.5, 1)

    def test_exp_09_float_total(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(1, 1.0)

    def test_exp_09_str_covered(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold("1", 1)

    def test_exp_09_str_total(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(0, "1")

    def test_exp_09_none_covered(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(None, 1)

    def test_exp_09_none_total(self) -> None:
        with self.assertRaises(TypeError):
            meets_threshold(0, None)

    def test_exp_10_both_pass(self) -> None:
        self.assertIs(evaluate_gate(95, 100, 19, 20), True)

    def test_exp_10_branches_fail(self) -> None:
        self.assertIs(evaluate_gate(95, 100, 18, 20), False)

    def test_exp_10_lines_fail(self) -> None:
        self.assertIs(evaluate_gate(94, 100, 19, 20), False)

    def test_exp_10_both_fail(self) -> None:
        self.assertIs(evaluate_gate(94, 100, 18, 20), False)

    def test_exp_10_invalid_branches(self) -> None:
        with self.assertRaises(ValueError):
            evaluate_gate(94, 100, 0, 0)

    def test_exp_10_invalid_branch_type(self) -> None:
        with self.assertRaises(TypeError):
            evaluate_gate(94, 100, False, 1)

    def test_exp_10_invalid_lines(self) -> None:
        with self.assertRaises(ValueError):
            evaluate_gate(0, 0, 1, 1)

    def test_exp_10_invalid_line_type(self) -> None:
        with self.assertRaises(TypeError):
            evaluate_gate(1, None, 1, 1)

    def test_exp_04_large_integers(self) -> None:
        self.assertIs(meets_threshold(95 * 10**18 - 1, 100 * 10**18), False)
