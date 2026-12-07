require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  PLACEMENTS = { 1 => [11, 20], 2 => [10, 22], 3 => [12, 20] }.freeze
  EXAMPLE = "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3\n".freeze

  def test_finds_the_light_in_the_middle_of_the_grid
    assert_equal 6, part1(EXAMPLE)
  end

  def test_places_a_light_after_orienting_the_grid
    assert_equal [12, 22], part2(EXAMPLE, 7, PLACEMENTS)
  end

  def test_finds_the_rotation_and_shift_that_match_every_placement
    positions = grid_positions(wiring(EXAMPLE))

    fitted = fit_orientation(positions, PLACEMENTS)

    assert_equal [[-1, 0, 0, -1], [12, 22]], fitted
  end

  def test_has_no_offset_when_the_placements_disagree
    positions = grid_positions(wiring(EXAMPLE))

    assert_nil offset_for(positions, PLACEMENTS, [1, 0, 0, 1])
  end

  def test_finds_the_offset_when_every_placement_agrees
    positions = grid_positions(wiring(EXAMPLE))

    assert_equal [12, 22], offset_for(positions, PLACEMENTS, [-1, 0, 0, -1])
  end

  def test_pairs_each_placed_light_with_its_grid_position
    positions = { 1 => [1, 2], 2 => [0, 0] }

    assert_equal [[[1, 2], [5, 6]]], anchors(positions, { 1 => [5, 6] })
  end

  def test_turns_a_point_with_a_matrix
    assert_equal [-2, 1], turn([1, 2], [0, -1, 1, 0])
  end

  def test_shifts_a_point
    assert_equal [4, 1], shift([1, 2], [3, -1])
  end

  def test_subtracts_one_point_from_another
    assert_equal [-2, 3], difference([1, 5], [3, 2])
  end

  def test_gives_every_light_grid_coordinates
    expected = { 7 => [0, 0], 5 => [1, 0], 8 => [0, 1], 2 => [2, 0],
                 6 => [1, 1], 3 => [0, 2], 9 => [2, 1], 1 => [1, 2],
                 4 => [2, 2] }

    assert_equal expected, grid_positions(wiring(EXAMPLE))
  end

  def test_measures_from_a_corner_and_its_neighbor_corner
    near, across = reference_distances(wiring(EXAMPLE))

    pairs = [7, 2, 4].map { |light| [near[light], across[light]] }

    assert_equal [[0, 2], [2, 0], [4, 2]], pairs
  end

  def test_picks_the_corner_next_to_the_origin
    assert_equal 3, adjacent_corner({ 3 => 2, 4 => 4 }, [4, 3])
  end

  def test_turns_two_distances_into_a_coordinate
    assert_equal [1, 2], coordinates(3, 2, 2)
  end

  def test_finds_the_light_equally_far_from_every_corner
    graph = wiring(EXAMPLE)

    assert_equal 6, middle(graph, corners(graph))
  end

  def test_compares_distances_to_every_corner
    maps = [{ 1 => 2, 2 => 1 }, { 1 => 2, 2 => 3 }]

    assert_equal [true, false], [1, 2].map { |light| equidistant?(maps, light) }
  end

  def test_picks_lights_with_only_two_connections_as_corners
    graph = wiring(EXAMPLE)

    assert_equal [2, 3, 4, 7], corners(graph).sort
  end

  def test_measures_distance_from_a_light_to_every_light
    graph = wiring("1-2\n2-3\n")

    assert_equal({ 1 => 0, 2 => 1, 3 => 2 }, distances_from(graph, 1))
  end

  def test_groups_lights_by_distance_from_a_light
    graph = wiring("1-2\n2-3\n")

    assert_equal [[1], [2], [3]], rings(graph, 1)
  end

  def test_widens_to_lights_not_seen_yet
    graph = wiring("1-2\n2-3\n")

    assert_equal [[2], Set[1, 2]], widen(graph, [1], Set[1])
  end

  def test_drops_repeated_and_seen_lights
    assert_equal [3, 4], unseen([3, 1, 3, 4], Set[1, 2])
  end

  def test_connects_lights_in_both_directions
    assert_equal({ 1 => [2], 2 => [1, 3], 3 => [2] }, wiring("1-2\n2-3\n"))
  end

  def test_links_every_pair_in_both_directions
    assert_equal [[1, 2], [2, 1]], both_ways([[1, 2]])
  end

  def test_lists_each_neighbor_once_in_order
    assert_equal [2, 5], neighbors_of([[1, 5], [1, 2], [1, 5]])
  end

  def test_reads_the_links_of_one_line
    assert_equal [[6, 9], [6, 8]], line_links("6-9,8\n")
  end

  def test_reads_each_line_as_a_light_and_its_neighbors
    assert_equal [[7, 8], [6, 9], [6, 8]], links("7-8\n6-9,8\n")
  end

  def test_uses_the_puzzle_light_and_placements_without_arguments
    expected = [2026, { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }]

    assert_equal expected, options([])
  end

  def test_parses_options_from_arguments
    assert_equal [7, { 1 => [11, 20] }], parse_options(%w[7 1=11,20])
  end

  def test_reads_light_and_placements_from_arguments
    expected = [7, { 1 => [11, 20], 2 => [10, 22] }]

    assert_equal expected, options(%w[7 1=11,20 2=10,22])
  end

  def test_parses_a_placement
    assert_equal [3, [12, 20]], parse_placement('3=12,20')
  end
end
