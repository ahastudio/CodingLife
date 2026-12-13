require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  TEXT = File.read(File.join(__dir__, 'example.txt')).freeze
  CROSS = ['#.#', '...', '#.#'].freeze
  ROOMS = { 'a' => [['a'], CROSS] }.freeze
  GAP = UNREACHABLE
  LINK = Array.new(6) { Array.new(6, GAP) }.tap { |m| m[0][1] = 2 }.freeze
  LINKS = { 'a' => { portal: [[0, 1, 2]], start: [], finish: [] } }.freeze

  def test_part1
    assert_equal 19_472_200, part1(TEXT)
  end

  def test_distance_across
    assert_equal 40, distance_across(parse(TEXT), 0)
  end

  def test_parse
    rooms = parse(TEXT)

    assert_equal %w[T t 9 2], rooms.keys
    assert_equal '92tt9', rooms['T'].first.first
    assert_equal '##.##', rooms['T'].last.last
  end

  def test_expanded
    links = expanded(ROOMS, 0)

    assert_equal base_links(CROSS), links['a']
  end

  def test_base_links
    assert_equal [[0, 1, 2], [0, 2, 2], [0, 3, 2]],
                 base_links(CROSS)[:portal].first(3)
  end

  def test_next_links
    links = { 'a' => base_links(CROSS) }

    assert_equal links, next_links(ROOMS, links)
  end

  def test_next_room
    links = { 'a' => base_links(CROSS) }

    assert_equal links['a'], next_room(['a'], template_cache(links))
  end

  def test_parallel_map
    assert_equal [2, 4, 6], parallel_map([1, 2, 3]) { |item| item * 2 }
  end

  def test_forked
    assert_equal [1, 2], Marshal.load(forked { [1, 2] }.read)
    Process.waitall
  end

  def test_child
    reader, writer = IO.pipe
    fork { child(writer) { 7 } }
    writer.close

    assert_equal 7, Marshal.load(reader.read)
    Process.waitall
  end

  def test_collect
    readers = [forked { [1] }, forked { [2] }]

    assert_equal [1, 2], collect(readers)
  end

  def test_base_summary
    assert_equal [0, 2, 2, 2, GAP, 2], base_summary(CROSS)[START]
  end

  def test_border_ids
    assert_equal [[3], [5], [1], [7]], border_ids(CROSS)
  end

  def test_border_cells
    assert_equal [[0, 0], [1, 0], [2, 0]], border_cells(3).first
    assert_equal [[2, 0], [2, 1], [2, 2]], border_cells(3).last
  end

  def test_open_ids
    assert_equal [1, 4], open_ids(CROSS, [[0, 0], [0, 1], [1, 1]])
  end

  def test_terminal_sets
    sources, targets = terminal_sets([[1], [2], [3], [4]], [5], [6])

    assert_equal [[1], [2], [3], [4], [5]], sources
    assert_equal [[1], [2], [3], [4], [], [6]], targets
  end

  def test_grid_graph
    graph = grid_graph(CROSS)

    assert_equal [[4, 1]], graph[1]
    assert_equal [[1, 1], [7, 1], [3, 1], [5, 1]], graph[4]
  end

  def test_open_neighbors
    assert_equal [[1, 1], [7, 1], [3, 1], [5, 1]], open_neighbors(CROSS, 1, 1)
  end

  def test_neighbor_cells
    assert_equal [[0, 1], [2, 1], [1, 0], [1, 2]], neighbor_cells(1, 1)
  end

  def test_open_cell?
    assert open_cell?(CROSS, 1, 1)
    refute open_cell?(CROSS, 0, 0)
    refute open_cell?(CROSS, 1, -1)
    refute open_cell?(CROSS, 3, 1)
  end

  def test_compose
    expected = [0, 2, GAP, GAP, GAP, GAP]

    assert_equal expected, compose(['a'], template_cache(LINKS)).first
  end

  def test_tile_sides
    assert_equal [[18], [31], [8], [45]], tile_sides(3)
  end

  def test_tile_starts
    assert_equal [4, 22, 40], tile_starts(3)
  end

  def test_tile_ends
    assert_equal [17, 35, 53], tile_ends(3)
  end

  def test_tile_node
    assert_equal 31, tile_node(3, 1, 2, RIGHT)
    assert_equal tile_node(3, 0, 1, LEFT), tile_node(3, 0, 0, RIGHT)
    assert_equal tile_node(3, 1, 0, TOP), tile_node(3, 0, 0, BOTTOM)
  end

  def test_tile_base
    assert_equal 30, tile_base(3, 1, 2)
  end

  def test_shared_side
    assert_equal [0, 1, LEFT], shared_side(3, 0, 0, RIGHT)
    assert_equal [0, 2, RIGHT], shared_side(3, 0, 2, RIGHT)
    assert_equal [1, 0, TOP], shared_side(3, 0, 0, BOTTOM)
    assert_equal [2, 0, BOTTOM], shared_side(3, 2, 0, BOTTOM)
  end

  def test_crossing
    assert_equal [1, 0, 1, 0], [[0, 1, LEFT], [0, 0, LEFT],
                                [0, 0, RIGHT], [0, 2, RIGHT]]
      .map { |row, col, side| crossing(3, row, col, side) }
    assert_equal [1, 0, 1, 0], [[1, 0, TOP], [0, 0, TOP],
                                [0, 0, BOTTOM], [2, 0, BOTTOM]]
      .map { |row, col, side| crossing(3, row, col, side) }
    assert_equal 0, crossing(3, 0, 0, START)
  end

  def test_summarize
    graph = [[[1, 2]], [[2, 3]], []]
    expected = [[5, 2], [GAP] * 6]

    assert_equal expected, summarize(graph, [[0]], [[2], [1, 2]])
  end

  def test_distances_to
    assert_equal [5, 2, GAP], distances_to([0, 2, 5], [[2], [1, 2], []])
  end

  def test_tile_graph
    graph = tile_graph(['a'], template_cache(LINKS))

    assert_equal 6, graph.size
    assert_equal [[1, 2]], graph[0]
  end

  def test_template_cache
    cache = template_cache(LINKS)

    assert_equal [[0, 1, 2]], cache[[1, 'a', 0, 0]]
    assert_equal [[0, 6, 3]], cache[[2, 'a', 0, 0]]
  end

  def test_stamp
    graph = Array.new(24) { [] }
    templates = { [2, 'a', 0, 0] => [[0, 6, 3]], [2, 'a', 0, 2] => [[0, 1, 2]] }
    stamp(graph, templates, 2, 'a', 0, 0)
    stamp(graph, templates, 2, 'a', 0, 1)

    assert_equal [[6, 3]], graph[0]
    assert_equal [[7, 2]], graph[6]
  end

  def test_link
    graph = Array.new(24) { [] }
    link(graph, 6, 0, 1, 2)

    assert_equal [[7, 2]], graph[6]
  end

  def test_tiles
    assert_equal [['a', 0, 0], ['b', 0, 1], ['c', 1, 0]], tiles(%w[ab c_])
                                                          .first(3)
  end

  def test_band
    assert_equal [0, 1, 2], (0..2).map { |index| band(index, 3) }
  end

  def test_template
    assert_equal [[0, 6, 3]], template(LINKS, 2, 'a', 0, 0)
    assert_equal [[0, 1, 2]], template(LINKS, 2, 'a', 0, 2)
  end

  def test_relative
    assert_equal [0, 6, 3], relative(2, 0, 0, [0, 1, 2])
  end

  def test_tile_links
    links = { portal: [1], start: [2], finish: [3] }

    assert_equal [1, 2], tile_links(links, 3, 0)
    assert_equal [1, 3], tile_links(links, 3, 2)
    assert_equal [1], tile_links(links, 3, 1)
  end

  def test_classified_edges
    matrix = Array.new(6) { Array.new(6, GAP) }
    matrix[0][1] = 2
    matrix[START][LEFT] = 3
    matrix[TOP][FINISH] = 4

    assert_equal({ portal: [[0, 1, 2]], start: [[START, 0, 3]],
                   finish: [[TOP, FINISH, 4]] }, classified_edges(matrix))
  end

  def test_edge_class
    assert_equal :start, edge_class(START, FINISH)
    assert_equal :finish, edge_class(LEFT, FINISH)
    assert_equal :portal, edge_class(LEFT, RIGHT)
  end

  def test_matrix_edges
    assert_equal [[0, 1, 2]], matrix_edges(LINK)
  end

  def test_shortest
    graph = [[[1, 2]], [[2, 3]], [], []]

    assert_equal [0, 2, 5, GAP], shortest(graph, [0])
  end

  def test_start_distances
    assert_equal [0, GAP, 0], start_distances(3, [0, 2])
  end

  def test_drain
    graph = [[[1, 2]], []]

    assert_equal [0, 2], drain(graph, [0, GAP], [0])
  end

  def test_settle
    graph = [[[1, 2]], []]
    dist = [0, GAP]
    queue = [0]
    settle(graph, dist, queue)

    assert_equal [0, 2], dist
    assert_equal [5], queue
  end

  def test_push
    graph = [[], []]
    dist = [GAP, GAP]
    queue = []
    push(graph, dist, queue, 1, 4)
    push(graph, dist, queue, 0, 2)
    push(graph, dist, queue, 0, 3)

    assert_equal [9, 4], queue
    assert_equal [2, 4], dist
  end

  def test_pack
    assert_equal 32, pack([0] * 10, 3, 2)
  end

  def test_enqueue
    assert_equal [9, 6, 4], enqueue([9, 4], 6)
  end

  def test_slot
    assert_equal 1, slot([9, 4], 6)
    assert_equal 2, slot([9, 4], 1)
  end
end
