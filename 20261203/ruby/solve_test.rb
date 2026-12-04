require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  ONE_SQUARE = [
    "#...#\n.....\n.....\n.....\n#...#\n",
    ".#..#\n.....\n.....\n.#..#\n.....\n",
    ".....\n.....\n.##..\n.##..\n.....\n",
    "#.###\n.##.#\n##.##\n.#.#.\n.##.#\n"
  ].freeze

  TWO_SQUARES = [
    "#..#\n.##.\n.##.\n#..#\n",
    "#...#\n.....\n..#.#\n.....\n#.#.#\n",
    "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#\n",
    ".##..\n.##.#\n.....\n#.##.\n..##.\n"
  ].freeze

  def test_counts_one_square
    assert_equal [1] * 4, ONE_SQUARE.map { |map| part1(map) }
  end

  def test_counts_two_squares
    assert_equal [2] * 4, TWO_SQUARES.map { |map| part1(map) }
  end

  def test_counts_small_and_large_squares
    assert_equal 5, part1("#.#.#\n.....\n#.#.#\n.....\n#.#.#\n")
  end

  def test_counts_every_square_in_a_full_map
    assert_equal 30, part1("#####\n" * 5)
  end

  def test_counts_nothing_without_trees
    assert_equal 0, part1("...\n...\n...\n")
  end

  def test_counts_aligned_squares_of_one_side_length
    assert_equal 2, aligned_squares_of_side([0b11, 0b11, 0b11], 1)
  end

  def test_pairs_each_row_with_the_row_below_at_a_distance
    assert_equal [[1, 3], [2, 4]], row_pairs([1, 2, 3, 4], 2)
  end

  def test_counts_set_bits
    assert_equal 3, popcount(0b10101)
  end

  def test_keeps_columns_where_both_rows_have_a_pair
    assert_equal 0b010, square_columns(0b0111, 0b0110, 1)
  end

  def test_keeps_columns_that_start_a_pair
    assert_equal 0b001, paired_columns(0b101, 2)
  end

  def test_turns_each_row_into_a_tree_mask
    assert_equal [0b101, 0b010], row_masks("#.#\n.#.\n")
  end

  ROTATED_ONE_SQUARE = [
    "#...#\n.....\n.....\n.....\n#...#\n",
    ".#...\n....#\n.....\n#....\n...#.\n",
    "..#..\n.....\n#...#\n.....\n..#..\n",
    "....#..\n.......\n#......\n.......\n......#\n.......\n..#....\n"
  ].freeze

  ROTATED_SIX_SQUARES = [
    "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#\n",
    "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..\n"
  ].freeze

  def test_counts_rotated_squares_one
    assert_equal [1] * 4, ROTATED_ONE_SQUARE.map { |map| part2(map) }
  end

  def test_counts_rotated_squares_six
    assert_equal [6] * 2, ROTATED_SIX_SQUARES.map { |map| part2(map) }
  end

  def test_counts_rotated_squares_in_an_irregular_map
    assert_equal 5, part2("#.###\n.##.#\n##.##\n.#.#.\n.##.#\n")
  end

  def test_counts_every_rotated_square_in_a_full_map
    assert_equal 196, part2("#######\n" * 7)
  end

  def test_counts_squares_among_trees
    assert_equal 1, count_squares(tree_points("##\n##\n"))
  end

  def test_finds_the_one_side_that_completes_each_square
    trees = tree_points("##\n##\n")

    assert_equal [[Complex(0, 0), Complex(1, 0)]], square_sides(trees)
  end

  def test_keeps_only_rightward_sides
    trees = [Complex(0, 0), Complex(2, 0), Complex(1, 1)]
    expected = [[Complex(0, 0), Complex(2, 0)], [Complex(0, 0), Complex(1, 1)]]

    assert_equal expected, rightward_sides(trees)
  end

  def test_accepts_sides_pointing_right_or_down_right
    origin = Complex(1, 1)
    targets = [Complex(2, 1), Complex(3, 4), Complex(1, 2), Complex(0, 1)]
    results = targets.map { |to| rightward?(origin, to) }

    assert_equal [true, true, false, false], results
  end

  def test_completes_a_tilted_square
    trees = tree_points(".#.\n#.#\n.#.\n").to_set

    assert completes_square?(trees, Complex(1, 0), Complex(2, 1))
  end

  def test_rejects_a_side_without_the_other_two_corners
    trees = tree_points(".#.\n..#\n.#.\n").to_set

    refute completes_square?(trees, Complex(1, 0), Complex(2, 1))
  end

  def test_points_from_a_side_to_the_opposite_side
    assert_equal Complex(-1, 1), across(Complex(1, 0), Complex(2, 1))
  end

  def test_collects_tree_positions_row_by_row
    expected = [Complex(0, 0), Complex(2, 0), Complex(1, 1)]

    assert_equal expected, tree_points("#.#\n.#.\n")
  end

  def test_collects_trees_of_one_row
    assert_equal [Complex(0, 1), Complex(2, 1)], row_trees('#.#', 1)
  end
end
