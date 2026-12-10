DIRECTIONS = [[-1, 0], [1, 0], [0, -1], [0, 1]].freeze
UNREACHABLE = Float::INFINITY

def part1(text)
  regions(text).map { |region| fewest_instructions(region) }.reduce(:*)
end

def regions(text)
  text.split("\n\n").map { |block| block.lines(chomp: true) }
end

def fewest_instructions(region)
  cheapest_assignment(cost_matrix(region))
end

def cost_matrix(region)
  shelters = find(region, 'S')
  find(region, '@').map { |robot| distances_to(region, robot, shelters) }
end

def cheapest_assignment(costs)
  costs.reduce({ 0 => 0 }) { |best, row| extend_assignment(best, row) }
       .values.min
end

def extend_assignment(best, row)
  options = best.flat_map { |used, total| pairings(used, total, row) }
  options.group_by(&:first).transform_values { |pairs| pairs.map(&:last).min }
end

def pairings(used, total, row)
  free = row.each_index.reject { |shelter| used[shelter] == 1 }
  free.map { |shelter| [used | (1 << shelter), total + row[shelter]] }
end

def distances_to(region, robot, shelters)
  reach = reach_from(region, robot)
  shelters.map { |shelter| reach.fetch(shelter, UNREACHABLE) }
end

def reach_from(region, start)
  distances_from(start, ->(cell) { open_neighbors(region, cell) })
end

def open_neighbors(region, (row, col))
  DIRECTIONS.map { |dr, dc| [row + dr, col + dc] }
            .reject { |r, c| region[r][c] == '#' }
end

def find(region, symbol)
  all = (0...region.size).to_a.product((0...region.first.size).to_a)
  all.select { |row, col| region[row][col] == symbol }
end

def part2(text)
  regions(text).map { |region| fewest_broadcasts(region) }.reduce(:*)
end

def fewest_broadcasts(region)
  robots, shelters = paired(region)
  solve = robots.size == 2 ? method(:converge) : method(:guided)
  solve[region, robots, shelters]
end

def converge(region, robots, shelters)
  size = span(region)
  meeting(explorer(pack(robots, size), pair_forward(region)),
          explorer(pack(shelters, size), pair_backward(region)))
end

def meeting((ahead, ahead_dist), (behind, behind_dist))
  join = ->(pair, depth) { best_join(pair, ahead_dist, behind_dist, depth) }
  ahead.zip(behind).with_index.filter_map(&join).first
end

def best_join((front, back), ahead_dist, behind_dist, depth)
  (joined(front, behind_dist, depth) + joined(back, ahead_dist, depth)).min
end

def joined(layer, other_dist, depth)
  layer.filter_map { |state| other_dist[state] }.map { |far| far + depth }
end

def guided(region, robots, shelters)
  lower = heuristic(region, shelters)
  attempt = ->(bound) { search(region, robots, shelters, lower, bound) }
  (lower[robots]..).lazy.filter_map(&attempt).first
end

def search(region, start, goal, lower, bound)
  within = ->(state, depth) { depth + lower[state] <= bound }
  layers, = explorer(start, forward(region), within)
  layers.find_index { |layer| layer.include?(goal) }
end

def heuristic(region, goals)
  tables = pair_tables(region, goals)
  ->(state) { farthest(tables, span(region), state) }
end

def farthest(tables, size, state)
  tables.map { |pair, table| pair_distance(table, state, pair, size) }.max || 0
end

def pair_distance(table, state, pair, size)
  table.fetch(pack(state.values_at(*pair), size), UNREACHABLE)
end

def pair_tables(region, goals)
  back = pair_backward(region)
  goals.each_index.to_a.combination(2).map do |pair|
    [pair, distances_from(pack(goals.values_at(*pair), span(region)), back)]
  end
end

def distances_from(origin, neighbors)
  layers, dist = explorer(origin, neighbors)
  layers.each { nil }
  dist
end

def paired(region)
  robots = find(region, '@')
  sheltered = homes(region, robots, find(region, 'S'))
  [robots, sheltered].map { |cells| indices(region, cells) }
end

def homes(region, robots, shelters)
  robots.map { |robot| (reach_from(region, robot).keys & shelters).first }
end

def indices(region, cells)
  cells.map { |cell| index(region, cell) }
end

def index(region, (row, col))
  row * region.first.size + col
end

def span(region)
  region.sum(&:size)
end

def pack(cells, size)
  cells.reduce(0) { |code, cell| code * size + cell }
end

def explorer(origin, neighbors, keep = ->(*) { true })
  claim, dist = claimer(origin, keep)
  layers = Enumerator.produce([origin]) do |layer|
    grow(layer, neighbors, claim, dist.fetch(layer.first) + 1)
  end
  [layers.lazy.take_while(&:any?), dist]
end

def grow(layer, neighbors, claim, depth)
  layer.flat_map(&neighbors).select { |state| claim[state, depth] }
end

def claimer(origin, keep)
  dist = { origin => 0 }
  claim = lambda do |state, depth|
    !dist.key?(state) && keep[state, depth] && dist.store(state, depth)
  end
  [claim, dist]
end

def forward(region)
  tables = move_tables(region)
  ->(state) { tables.map { |table| state.map { |cell| table[cell] } } }
end

def pair_forward(region)
  tables = move_tables(region)
  size = span(region)
  ->(code) { pair_moves(tables, code, size) }
end

def pair_moves(tables, code, size)
  first, second = code.divmod(size)
  tables.map { |table| pack([table[first], table[second]], size) }
end

def pair_backward(region)
  origins = move_tables(region).map { |table| preimages(region, table) }
  size = span(region)
  ->(code) { origins.flat_map { |pre| pair_origins(pre, code, size) } }
end

def pair_origins(pre, code, size)
  first, second = code.divmod(size).map { |cell| pre.fetch(cell, []) }
  first.product(second).map { |cells| pack(cells, size) }
end

def preimages(region, table)
  open_cells(region).group_by { |cell| table[cell] }
end

def move_tables(region)
  flat = region.join
  steps(region).map { |step| landings(flat, step) }
end

def steps(region)
  width = region.first.size
  [1, -1, width, -width]
end

def landings(flat, step)
  (0...flat.size).map { |cell| flat[cell + step] == '#' ? cell : cell + step }
end

def open_cells(region)
  flat = region.join
  (0...flat.size).reject { |cell| flat[cell] == '#' }
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV.fetch(0, 'input.txt'))
  puts part1(text), part2(text)
end
