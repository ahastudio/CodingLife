require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  FIRST = ['#######', '#@...S#', '#.###.#', '#@...S#', '#######'].freeze
  SECOND = ['#####', '#@.S#', '#####'].freeze
  TWO = ['#####', '#@.S#', '#####', '#@.S#', '#####'].freeze
  OFFICIAL = [
    '###################', '#@#...#@....#@....#', '#.#.#.#.###.#.#####',
    '#...#.#.#.#.#.#...#', '#.#####.#.#.#.#.#.#', '#....S#...#S#...#S#',
    '###################'
  ].freeze
  TEXT = "#{FIRST.join("\n")}\n\n#{SECOND.join("\n")}\n".freeze
  BOTH = "#{OFFICIAL.join("\n")}\n\n#{SECOND.join("\n")}\n".freeze

  def test_part1
    assert_equal 16, part1(TEXT)
  end

  def test_regions
    assert_equal [FIRST, SECOND], regions(TEXT)
  end

  def test_fewest_instructions
    assert_equal 8, fewest_instructions(FIRST)
    assert_equal 2, fewest_instructions(SECOND)
  end

  def test_cost_matrix
    assert_equal [[4, 6], [6, 4]], cost_matrix(FIRST)
  end

  def test_cheapest_assignment
    assert_equal 5, cheapest_assignment([[1, 2], [3, 4]])
    assert_equal 3, cheapest_assignment([[3, 9], [9, 0]])
  end

  def test_extend_assignment
    assert_equal({ 1 => 4, 2 => 3 }, extend_assignment({ 0 => 0 }, [4, 3]))
    assert_equal({ 3 => 7 }, extend_assignment({ 1 => 4 }, [9, 3]))
  end

  def test_pairings
    assert_equal [[1, 13], [2, 5], [4, 7]], pairings(0, 4, [9, 1, 3])
    assert_equal [[3, 5]], pairings(1, 4, [9, 1])
  end

  def test_distances_to
    assert_equal [2], distances_to(SECOND, [1, 1], [[1, 3]])
    assert_equal [6, 4], distances_to(FIRST, [1, 1], [[3, 5], [1, 5]])
    walled = ['#####', '#@#S#', '#####']

    assert_equal [Float::INFINITY], distances_to(walled, [1, 1], [[1, 3]])
  end

  def test_reach_from
    assert_equal({ [1, 1] => 0, [1, 2] => 1, [1, 3] => 2 },
                 reach_from(SECOND, [1, 1]))
  end

  def test_open_neighbors
    assert_equal [[1, 2]], open_neighbors(SECOND, [1, 1])
    assert_equal [[2, 1], [1, 2]], open_neighbors(FIRST, [1, 1])
  end

  def test_find
    assert_equal [[1, 1], [3, 1]], find(FIRST, '@')
    assert_equal [[1, 5], [3, 5]], find(FIRST, 'S')
  end

  def test_part2
    assert_equal 21, part2(OFFICIAL.join("\n"))
    assert_equal 42, part2(BOTH)
  end

  def test_fewest_broadcasts
    assert_equal 21, fewest_broadcasts(OFFICIAL)
    assert_equal 2, fewest_broadcasts(SECOND)
    assert_equal 2, fewest_broadcasts(TWO)
  end

  def test_converge
    assert_equal 2, converge(TWO, [6, 16], [8, 18])
  end

  def test_meeting
    ahead = explorer(pack([6, 16], 25), pair_forward(TWO))
    behind = explorer(pack([8, 18], 25), pair_backward(TWO))

    assert_equal 2, meeting(ahead, behind)
  end

  def test_best_join
    assert_equal 5, best_join([[[1]], [[2]]], { [2] => 9 }, { [1] => 2 }, 3)
    assert_nil best_join([[[1]], [[2]]], {}, {}, 3)
  end

  def test_joined
    assert_equal [8], joined([[1], [2]], { [2] => 5 }, 3)
  end

  def test_guided
    assert_equal 21, guided(OFFICIAL, *paired(OFFICIAL))
    assert_equal 2, guided(SECOND, [6], [8])
  end

  def test_search
    lower = heuristic(SECOND, [8])

    assert_equal 2, search(SECOND, [6], [8], lower, 2)
    assert_nil search(SECOND, [6], [8], lower, 1)
  end

  def test_heuristic
    robots, shelters = paired(OFFICIAL)
    lower = heuristic(OFFICIAL, shelters)

    assert_includes 1..21, lower[robots]
    assert_equal 0, lower[shelters]
    assert_equal 0, heuristic(SECOND, [8])[[6]]
  end

  def test_farthest
    tables = [[[0, 1], { 34 => 7 }], [[1, 2], { 45 => 9 }]]

    assert_equal 9, farthest(tables, 10, [3, 4, 5])
    assert_equal 0, farthest([], 10, [3, 4, 5])
  end

  def test_pair_distance
    table = { 34 => 7 }

    assert_equal 7, pair_distance(table, [3, 9, 4], [0, 2], 10)
    assert_equal Float::INFINITY, pair_distance(table, [4, 3], [0, 1], 10)
  end

  def test_pair_tables
    tables = pair_tables(OFFICIAL, paired(OFFICIAL).last)

    assert_equal [[0, 1], [0, 2], [1, 2]], tables.map(&:first)
  end

  def test_distances_from
    dist = distances_from(pack([8, 8], 15), pair_backward(SECOND))

    assert_equal [0, 2], dist.values_at(pack([8, 8], 15), pack([6, 6], 15))
  end

  def test_paired
    assert_equal [[6], [8]], paired(SECOND)
    assert_equal [3, 3], paired(OFFICIAL).map(&:size)
  end

  def test_homes
    assert_equal [[1, 3]], homes(SECOND, [[1, 1]], [[1, 3]])
  end

  def test_indices
    assert_equal [6, 8], indices(SECOND, [[1, 1], [1, 3]])
  end

  def test_index
    assert_equal 8, index(SECOND, [1, 3])
  end

  def test_span
    assert_equal 15, span(SECOND)
  end

  def test_pack
    assert_equal 12, pack([1, 2], 10)
    assert_equal 0, pack([], 10)
  end

  def test_explorer
    layers, dist = explorer([6], forward(SECOND))

    assert_equal [[[6]], [[7]], [[8]]], layers.to_a
    assert_equal({ [6] => 0, [7] => 1, [8] => 2 }, dist)
  end

  def test_explorer_keeps_only_wanted_states
    layers, = explorer([6], forward(SECOND), ->(_, depth) { depth < 2 })

    assert_equal [[[6]], [[7]]], layers.to_a
  end

  def test_grow
    claim = ->(state, _) { state != [6] }

    assert_equal [[7]], grow([[6]], forward(SECOND), claim, 1)
  end

  def test_claimer
    claim, dist = claimer([6], ->(_, depth) { depth < 3 })

    assert claim.call([7], 1)
    refute claim.call([7], 1)
    assert claim.call([8], 2)
    refute claim.call([9], 3)
    assert_equal({ [6] => 0, [7] => 1, [8] => 2 }, dist)
  end

  def test_forward
    assert_equal [[7], [6], [6], [6]], forward(SECOND).call([6])
  end

  def test_pair_forward
    code = pack([6, 7], 15)

    assert_equal [113, 96, 97, 97], pair_forward(SECOND).call(code)
  end

  def test_pair_moves
    assert_equal [5], pair_moves([[1, 2, 3]], 1, 3)
  end

  def test_pair_backward
    code = pack([8, 8], 15)

    assert_equal [112, 113, 127, 128, 128, 128],
                 pair_backward(SECOND).call(code)
  end

  def test_pair_origins
    pre = { 0 => [1, 2], 1 => [3, 4] }

    assert_equal [13, 14, 23, 24], pair_origins(pre, 1, 10)
    assert_equal [], pair_origins({}, 51, 10)
  end

  def test_preimages
    table = move_tables(SECOND).first

    assert_equal({ 7 => [6], 8 => [7, 8] }, preimages(SECOND, table))
  end

  def test_move_tables
    right, left, down, up = move_tables(SECOND)

    assert_equal [7, 8, 8], right.values_at(6, 7, 8)
    assert_equal [6, 6, 7], left.values_at(6, 7, 8)
    assert_equal [6, 7, 8], down.values_at(6, 7, 8)
    assert_equal [6, 7, 8], up.values_at(6, 7, 8)
  end

  def test_steps
    assert_equal [1, -1, 5, -5], steps(SECOND)
  end

  def test_landings
    assert_equal [2, 2], landings('#..#', 1).values_at(1, 2)
  end

  def test_open_cells
    assert_equal [6, 7, 8], open_cells(SECOND)
  end
end
