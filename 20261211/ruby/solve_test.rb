require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  TEXT = File.read(File.join(__dir__, 'example.txt')).freeze
  ALWAYS = (-INFINITY...INFINITY)

  def test_part1
    assert_equal 36, part1(TEXT)
  end

  def test_part2
    assert_equal 2, part2(TEXT)
  end

  def test_covered
    assert_equal 5, covered([1, 3, 7, 10])
  end

  def test_parse
    assert_equal [[:add, 10, ALWAYS], [:sub, 3000, (2001...INFINITY)]],
                 parse(TEXT).first(2)
  end

  def test_instruction
    match = PATTERN.match('acc = 7 - acc if acc < 9')

    assert_equal [:sub, 7, (-INFINITY...9)], instruction(match)
  end

  def test_region_from
    assert_equal(-INFINITY...5, region_from('<', 5))
    assert_equal 6...INFINITY, region_from('>', 5)
    assert_equal ALWAYS, region_from(nil, 0)
  end

  def test_run_program
    assert_equal 36, run_program(parse(TEXT), 2026)
  end

  def test_step
    assert_equal 5, step(2, [:add, 3, ALWAYS])
    assert_equal 1, step(2, [:sub, 3, ALWAYS])
    assert_equal 2, step(2, [:add, 3, (6...INFINITY)])
  end

  def test_apply
    assert_equal 5, apply(:add, 3, 2)
    assert_equal 1, apply(:sub, 3, 2)
  end

  def test_inputs_for
    program = parse("acc = acc + 3\nacc = 10 - acc if acc > 5\n")

    assert_equal [1, 2, 3, 4], inputs_for(program, [4, 5])
  end

  def test_pull_back
    edges = pull_back([0, 10], [:add, 5, (-INFINITY...0)])

    assert_equal [-5, 10], edges
  end

  def test_before
    assert_equal [0, 3], before([0, 8], 3...9)
  end

  def test_after
    assert_equal [9, 12], after([0, 12], 3...9)
  end

  def test_move_back
    assert_equal [1, 5], move_back([11, 15], 1...5, :add, 10)
    assert_equal [1, 5], move_back([6, 10], 1...5, :sub, 10)
  end

  def test_transform
    assert_equal [4, 7, 9, 10], transform([1, 4, 6, 7], :add, 3)
    assert_equal [4, 5, 7, 10], transform([1, 4, 6, 7], :sub, 10)
  end

  def test_inverse
    assert_equal [:add, -3], inverse(:add, 3)
    assert_equal [:sub, 10], inverse(:sub, 10)
  end

  def test_clip
    assert_equal [2, 5, 8, 9], clip([0, 5, 8, 12], 2, 9)
    assert_equal [], clip([0, 5], 6, 9)
  end

  def test_count_through
    assert_equal 2, count_through([1, 4, 6], 4)
  end

  def test_count_below
    assert_equal 1, count_below([1, 4, 6], 4)
  end

  def test_join
    assert_equal [1, 9], join([1, 3], [3, 6], [6, 9])
  end

  def test_glue
    assert_equal [1, 3, 5, 6], glue([1, 3], [5, 6])
    assert_equal [1, 6], glue([1, 3], [3, 6])
    assert_equal [], glue([], [])
  end
end
