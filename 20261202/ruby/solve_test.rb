require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  def test_sums_distances_of_the_program
    assert_equal 16, part1("obbvb\n")
  end

  def test_sums_distances_for_each_color_once
    assert_equal 11, part1('roygbv')
  end

  def test_sums_distances_in_reverse_order
    assert_equal 30, part1('vbgyor')
  end

  def test_sums_distances_for_the_same_color
    assert_equal 35, part1('vvvvvv')
  end

  def test_rearranges_program_for_the_longest_distance
    assert_equal 32, part2('rybryb')
  end

  def test_rearranges_with_leftover_colors
    assert_equal 33, part2('vrvbvg')
  end

  def test_rearranges_repeated_colors
    assert_equal 55, part2('groovyyoyo')
  end

  def test_rearranges_full_cycles
    assert_equal 103, part2('roygbvroygbvroygbv')
  end

  def test_sums_distances_from_the_start
    assert_equal 16, total_distance(%w[o b b v b])
  end

  def test_pairs_each_move_with_its_origin
    assert_equal [%w[r o], %w[o b]], legs(%w[o b]).to_a
  end

  def test_moves_to_the_next_waypoint_of_a_color
    assert_equal 3, distance('o', 'b')
  end

  def test_moves_a_full_cycle_for_the_same_color
    assert_equal 6, distance('r', 'r')
  end

  def test_wraps_around_the_pattern
    assert_equal 1, distance('v', 'r')
  end

  def test_rearranges_colors_farthest_first
    assert_equal %w[r r b b y y], rearrange('rybryb'.chars)
  end

  def test_rearranges_an_empty_program
    assert_equal [], rearrange([])
  end

  def test_start_color_comes_first
    assert_equal 0, steps_behind_start('r')
  end

  def test_counts_steps_backward_from_the_start
    steps = %w[v b g y o].map { |color| steps_behind_start(color) }

    assert_equal [1, 2, 3, 4, 5], steps
  end
end
