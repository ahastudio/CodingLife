require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  TEXT = <<~TEXT.freeze
    SHOVEL is between C and D
    A is at 100,200
    X is +1,+1 from Z
    B is +10,-20 from A
    C is between A and B
    Y is +4,+4 from A
    D is +6,+10 from C
    Y is between A and Z
    the elf lost his hat
  TEXT

  def test_finds_the_shovel
    assert_equal [108, 195], part1(TEXT)
  end

  def test_finds_the_x_by_using_every_line_in_both_directions
    assert_equal [109, 209], part2(TEXT)
  end

  def test_shows_halves_exactly
    assert_equal [Rational(1, 2), 1], coordinates(Complex(0.5r, 1r))
  end

  def test_keeps_whole_numbers_as_integers
    assert_equal [3, Rational(1, 2)], [exact(3r), exact(1r / 2)]
  end

  def test_locates_a_name_only_when_the_equations_fix_it
    solved = solve(equations("A is at 1,2\nB is +1,+1 from C\n"))

    located = %w[A B].map { |name| locate(name, solved) }

    assert_equal [Complex(1, 2), nil], located
  end

  def test_solves_equations_one_by_one
    solved = solve(equations("A is at 1,2\nB is +1,+1 from A\n"))

    points = %w[A B].map { |name| solved[name].last }

    assert_equal [Complex(1, 2), Complex(2, 3)], points
  end

  def test_ignores_an_equation_that_adds_nothing_new
    solved = solve(equations("A is at 1,2\n"))

    assert_equal solved, add(solved, [{ 'A' => 1r }, Complex(1, 2)])
  end

  def test_removes_known_names_from_an_equation
    solved = solve(equations("A is at 1,2\n"))
    reduced = substitute([{ 'B' => 1r, 'A' => -1r }, Complex(1, 1)], solved)

    assert_equal [{ 'B' => 1r }, Complex(2, 3)], reduced
  end

  def test_finds_the_known_names_in_an_equation
    solved = { 'A' => [{ 'A' => 1r }, 0r] }

    equation = [{ 'A' => 2r, 'B' => 1r }, 0r]

    assert_equal({ 'A' => 2r }, known_terms(equation, solved))
  end

  def test_inserts_a_row_and_frees_its_name_from_the_other_rows
    solved = { 'B' => [{ 'B' => 1r, 'A' => -1r }, Complex(1, 1)] }
    inserted = insert(solved, [{ 'A' => 2r }, Complex(2, 4)])

    assert_equal [{ 'B' => 1r }, Complex(2, 3)], inserted['B']
  end

  def test_eliminates_a_name_from_every_row
    solved = { 'B' => [{ 'B' => 1r, 'A' => -1r }, Complex(1, 1)] }
    eliminated = eliminate(solved, 'A', [{ 'A' => 1r }, Complex(1, 2)])

    assert_equal [{ 'B' => 1r }, Complex(2, 3)], eliminated['B']
  end

  def test_removes_a_name_only_from_equations_that_use_it
    row = [{ 'A' => 1r }, Complex(1, 2)]
    other = [{ 'C' => 1r }, Complex(5, 5)]
    used = [{ 'B' => 1r, 'A' => -1r }, Complex(1, 1)]

    assert_equal [other, [{ 'B' => 1r }, Complex(2, 3)]],
                 [free_of(other, 'A', row), free_of(used, 'A', row)]
  end

  def test_reads_a_coefficient_or_zero
    equation = [{ 'A' => 2r }, 0r]

    coefficients = %w[A B].map { |name| coefficient(equation, name) }

    assert_equal [2r, 0r], coefficients
  end

  def test_subtracts_a_multiple_of_one_equation_from_another
    equation = [{ 'A' => 2r, 'B' => 1r }, Complex(4, 4)]
    other = [{ 'A' => 1r }, Complex(1, 1)]

    assert_equal [{ 'B' => 1r }, Complex(2, 2)], combine(equation, 2r, other)
  end

  def test_drops_terms_that_cancel_out
    terms = merge_terms({ 'A' => 1r, 'B' => 1r }, { 'A' => 1r }, 1r)

    assert_equal({ 'B' => 1r }, terms)
  end

  def test_scales_an_equation
    scaled = scale([{ 'A' => 2r }, Complex(2, 4)], 1r / 2)

    assert_equal [{ 'A' => 1r }, Complex(1, 2)], scaled
  end

  def test_reads_equations_and_skips_other_lines
    text = "A is at 1,2\nnothing here\nB is +1,+1 from A\n"

    assert_equal 2, equations(text).size
  end

  def test_reads_one_line_as_an_equation
    assert_equal [{ 'A' => 1r }, Complex(1, -2)], equation('A is at 1,-2')
  end

  def test_builds_an_absolute_equation
    expected = [{ 'A' => 1r }, Complex(123, 456)]

    assert_equal expected, at_equation('A', '123', '456')
  end

  def test_builds_a_relative_equation
    expected = [{ 'B' => 1r, 'A' => -1r }, Complex(-2, 8)]

    assert_equal expected, offset_equation('B', '-2', '+8', 'A')
  end

  def test_builds_a_halfway_equation
    expected = [{ 'Z' => 2r, 'X' => -1r, 'Y' => -1r }, 0r]

    assert_equal expected, between_equation('Z', 'X', 'Y')
  end
end
