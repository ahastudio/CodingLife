require 'etc'

EXPANSIONS = 8
ROOT = 'T'
TERMINALS = 6
LEFT, RIGHT, TOP, BOTTOM, START, FINISH = (0...TERMINALS).to_a
UNREACHABLE = Float::INFINITY
ROOM = /Room "(.)":\n\n(.*?)\n\n(.*?)(?:\n\n|\n?\z)/m

def part1(text)
  distance_across(parse(text), EXPANSIONS)
end

def distance_across(rooms, expansions)
  templates = template_cache(expanded(rooms, expansions))
  compose(rooms.fetch(ROOT).first, templates)[START][FINISH]
end

def parse(text)
  text.scan(ROOM).to_h do |name, names, walls|
    [name, [names.lines(chomp: true), walls.lines(chomp: true)]]
  end
end

def expanded(rooms, expansions)
  start = rooms.transform_values { |_, walls| base_links(walls) }
  expansions.times.reduce(start) { |links, _| next_links(rooms, links) }
end

def base_links(walls)
  classified_edges(base_summary(walls))
end

def next_links(rooms, links)
  cache = template_cache(links)
  composed = parallel_map(rooms.values) { |names, _| next_room(names, cache) }
  rooms.keys.zip(composed).to_h
end

def next_room(names, templates)
  classified_edges(compose(names, templates))
end

def parallel_map(items, &work)
  size = (items.size / Etc.nprocessors.to_f).ceil
  readers = items.each_slice(size).map { |chunk| forked { chunk.map(&work) } }
  collect(readers)
end

def forked(&work)
  reader, writer = IO.pipe
  fork { child(writer, &work) }
  reader.tap { writer.close }
end

def child(writer)
  writer.write(Marshal.dump(yield))
  exit!(0)
end

def collect(readers)
  results = readers.flat_map { |reader| Marshal.load(reader.read) }
  results.tap { Process.waitall }
end

def base_summary(walls)
  sides = border_ids(walls)
  summarize(grid_graph(walls), *terminal_sets(sides, sides[0], sides[1]))
end

def border_ids(walls)
  border_cells(walls.size).map { |cells| open_ids(walls, cells) }
end

def border_cells(size)
  edge = (0...size).to_a
  [edge.product([0]), edge.product([size - 1]),
   [0].product(edge), [size - 1].product(edge)]
end

def open_ids(walls, cells)
  open = cells.select { |row, col| open_cell?(walls, row, col) }
  open.map { |row, col| row * walls.size + col }
end

def terminal_sets(sides, starts, finishes)
  [sides + [starts], sides + [[], finishes]]
end

def grid_graph(walls)
  size = walls.size
  (0...size * size).map { |id| open_neighbors(walls, *id.divmod(size)) }
end

def open_neighbors(walls, row, col)
  open = neighbor_cells(row, col).select { |i, j| open_cell?(walls, i, j) }
  open.map { |i, j| [i * walls.size + j, 1] }
end

def neighbor_cells(row, col)
  [[row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]]
end

def open_cell?(walls, row, col)
  [row, col].all? { _1.between?(0, walls.size - 1) } && walls[row][col] == '.'
end

def compose(names, templates)
  size = names.size
  sets = terminal_sets(tile_sides(size), tile_starts(size), tile_ends(size))
  summarize(tile_graph(names, templates), *sets)
end

def tile_sides(size)
  mid = size / 2
  [[tile_node(size, mid, 0, LEFT)], [tile_node(size, mid, size - 1, RIGHT)],
   [tile_node(size, 0, mid, TOP)], [tile_node(size, size - 1, mid, BOTTOM)]]
end

def tile_starts(size)
  (0...size).map { |row| tile_node(size, row, 0, START) }
end

def tile_ends(size)
  (0...size).map { |row| tile_node(size, row, size - 1, FINISH) }
end

def tile_node(size, row, col, terminal)
  row, col, terminal = shared_side(size, row, col, terminal)
  tile_base(size, row, col) + terminal
end

def tile_base(size, row, col)
  (row * size + col) * TERMINALS
end

def shared_side(size, row, col, terminal)
  return [row, col + 1, LEFT] if terminal == RIGHT && col < size - 1
  return [row + 1, col, TOP] if terminal == BOTTOM && row < size - 1

  [row, col, terminal]
end

def crossing(size, row, col, terminal)
  gate = { LEFT => col.positive?, TOP => row.positive?,
           RIGHT => col < size - 1, BOTTOM => row < size - 1 }
  gate.fetch(terminal, false) ? 1 : 0
end

def summarize(graph, sources, targets)
  rows = sources.map { |from| distances_to(shortest(graph, from), targets) }
  rows + [Array.new(TERMINALS, UNREACHABLE)]
end

def distances_to(dist, targets)
  targets.map { |nodes| nodes.map { |node| dist[node] }.min || UNREACHABLE }
end

def tile_graph(names, templates)
  graph = Array.new(names.size**2 * TERMINALS) { [] }
  tiles(names).each { |tile| stamp(graph, templates, names.size, *tile) }
  graph
end

def template_cache(links)
  Hash.new { |cache, key| cache[key] = template(links, *key) }
end

def stamp(graph, templates, size, name, row, col)
  base = tile_base(size, row, col)
  key = [size, name, band(row, size), band(col, size)]
  templates[key].each { |from, to, cost| link(graph, base, from, to, cost) }
end

def link(graph, base, from, to, cost)
  graph[base + from] << [base + to, cost]
end

def tiles(names)
  names.each_with_index.flat_map do |line, row|
    line.each_char.with_index.map { |name, col| [name, row, col] }
  end
end

def band(index, size)
  return 0 if index.zero?

  index == size - 1 ? 2 : 1
end

def template(links, size, name, row_band, col_band)
  row, col = [row_band, col_band].map { |band| [0, 1, size - 1].fetch(band) }
  edges = tile_links(links.fetch(name), size, col)
  edges.map { |edge| relative(size, row, col, edge) }
end

def relative(size, row, col, (from, to, weight))
  base = tile_base(size, row, col)
  [tile_node(size, row, col, from) - base,
   tile_node(size, row, col, to) - base, weight + crossing(size, row, col, to)]
end

def tile_links(links, size, col)
  starts = col.zero? ? links[:start] : []
  finishes = col == size - 1 ? links[:finish] : []
  links[:portal] + starts + finishes
end

def classified_edges(matrix)
  groups = matrix_edges(matrix).group_by { |from, to, _| edge_class(from, to) }
  %i[portal start finish].to_h { |kind| [kind, groups.fetch(kind, [])] }
end

def edge_class(from, to)
  return :start if from == START

  to == FINISH ? :finish : :portal
end

def matrix_edges(matrix)
  pairs = (0...TERMINALS).to_a.permutation(2)
  edges = pairs.map { |from, to| [from, to, matrix[from][to]] }
  edges.select { |_, _, weight| weight < UNREACHABLE }
end

def shortest(graph, sources)
  dist = start_distances(graph.size, sources)
  drain(graph, dist, sources.map { |source| pack(graph, 0, source) })
end

def start_distances(count, sources)
  Array.new(count, UNREACHABLE).tap { |dist| sources.each { dist[_1] = 0 } }
end

def drain(graph, dist, queue)
  settle(graph, dist, queue) until queue.empty?
  dist
end

def settle(graph, dist, queue)
  cost, node = queue.pop.divmod(graph.size)
  return if cost > dist[node]

  graph[node].each { |to, weight| push(graph, dist, queue, to, cost + weight) }
end

def push(graph, dist, queue, node, cost)
  return unless cost < dist[node]

  dist[node] = cost
  enqueue(queue, pack(graph, cost, node))
end

def pack(graph, cost, node)
  cost * graph.size + node
end

def enqueue(queue, key)
  queue.insert(slot(queue, key), key)
end

def slot(queue, key)
  queue.bsearch_index { |known| known <= key } || queue.size
end

if $PROGRAM_NAME == __FILE__
  puts part1(File.read(ARGV.fetch(0)))
end
