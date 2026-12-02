require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  EXAMPLE_IDS = '57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76'

  def test_multiplies_three_most_common_ids
    assert_equal 186_276, part1(EXAMPLE_IDS)
  end

  def test_multiplies_three_least_common_ids
    assert_equal 193_050, part2(EXAMPLE_IDS)
  end

  def test_orders_by_frequency
    assert_equal [3, 2], most_frequent([1, 2, 2, 3, 3, 3], 2)
  end

  def test_orders_by_rarity
    assert_equal [1, 2], least_frequent([1, 2, 2, 3, 3, 3], 2)
  end

  def test_allows_tie_outside_the_cut_off
    assert_equal [1], most_frequent([1, 1, 1, 2, 3], 1)
  end

  def test_allows_tie_outside_the_cut_off_for_least_frequent
    assert_equal [3], least_frequent([1, 1, 1, 2, 2, 3], 1)
  end
end
