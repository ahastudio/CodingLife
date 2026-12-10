require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  TINY = "F-7\n|#|\nL-J\n".freeze

  EXAMPLE = <<~GRID.freeze
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
  GRID

  DEDUCED = <<~GRID.freeze
    F7F-.....7
    |||F..|L..
    ..||FJL-..
    ...LJF-..J
    L..7#L..-7
    F..JF-.F7|
    |F7#L..|||
    |||F...JLJ
    ||||..---7
    LJLJL----J
  GRID

  PARTIAL = "F-7#F7\nL.....\nF..JF.\nL..7..\nF.....\nL-J#LJ\n".freeze

  REPAIRED = <<~GRID.freeze
    F-7#F7
    L7|FJ|
    FJLJFJ
    L7F7L7
    FJ|L7|
    L-J#LJ
  GRID

  LOOP = <<~GRID.freeze
    F7F-7F7F-7
    |||FJ||L7|
    ||||FJL-J|
    |LJLJF---J
    L--7#L---7
    F--JF-7F7|
    |F7#L7||||
    |||F7|LJLJ
    |||||L---7
    LJLJL----J
  GRID

  def test_part2
    assert_equal 662_985, part2(PARTIAL)
    assert_equal 2_663_193, part2(EXAMPLE)
  end

  def test_repair_completes_a_single_closed_loop
    assert_equal REPAIRED, render(repair(parse(PARTIAL)))
    assert_equal LOOP, render(repair(parse(EXAMPLE)))
  end

  def test_part1
    assert_equal 50_104, part1(TINY)
    assert_equal 1_853_455, part1(EXAMPLE)
  end

  def test_part2
    assert_equal 662_985, part2(PARTIAL)
    assert_equal 2_663_193, part2(EXAMPLE)
  end

  def test_repair_completes_a_single_closed_loop
    cells, width = deduce(parse(PARTIAL))
    assert_equal REPAIRED, render(repair(cells, width), width)
    cells, width = deduce(parse(EXAMPLE))
    assert_equal LOOP, render(repair(cells, width), width)
  end

  def test_settle_fills_in_only_what_is_certain
    cells, width = parse(EXAMPLE)
    settled, = settle(cells, width, interior(cells), blank(cells))

    assert_equal DEDUCED, render(settled, width)
  end

  def test_settle_removes_shapes_that_contradict_neighbors
    cells, width = parse("F..\n...\n")
    settled, = settle(cells, width, interior(cells), blank(cells))

    assert_equal MASKS[4], settled.getbyte(2 * width + 1)
  end

  def test_settle_reports_contradictions_as_nil
    cells, width = parse(".#\n")

    assert_nil settle(cells, width, interior(cells), blank(cells))
  end

  def test_refine_keeps_only_shapes_that_link_back
    cells, width = parse("F.\n..\n")

    assert_equal MASKS[3], refine(cells, width, width + 2)
  end

  def test_merge_closes_a_loop_only_when_it_covers_every_cell
    path = [[0, 1], [1, 2], [2, 3]]
    forest = path.reduce(singles(4)) { |trees, edge| merge(trees, 4, *edge) }

    assert merge(forest.dup, 4, 3, 0)
    assert_nil merge(forest.dup, 5, 3, 0)
  end

  def singles(count)
    Array.new(count, -1)
  end

  def test_cost_scales_by_row_and_column
    assert_equal 13 * 2026, cost(MASKS[5], 26, 3)
  end

  def test_cost_ignores_undecided_and_obstructed_tiles
    assert_equal 0, cost(ANY_TRACE, 1, 1)
    assert_equal 0, cost(OBSTACLE, 1, 1)
  end

  def test_parse_pads_the_grid_with_obstacles
    cells, width = parse(".#\n")

    assert_equal [OBSTACLE] * 4 + [OBSTACLE, ANY_TRACE, OBSTACLE, OBSTACLE] +
                 [OBSTACLE] * 4, cells.bytes
    assert_equal 4, width
  end
end
