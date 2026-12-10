SHAPES = %w[| - F 7 L J #].freeze
LINKS = %w[ud lr dr dl ur ul].push('').freeze
DIRECTIONS = %w[u d l r].freeze
OPPOSITES = DIRECTIONS.zip(%w[d u r l]).to_h.freeze
MASKS = SHAPES.each_index.map { |shape| 1 << shape }.freeze
OBSTACLE = MASKS.last
ANY_TRACE = OBSTACLE - 1
COSTS = MASKS.first(6).zip([2, 3, 5, 7, 11, 13]).to_h.freeze
NONE = [].freeze

def compatible?(own, direction, other)
  links = LINKS[own].include?(direction)
  links == LINKS[other].include?(OPPOSITES[direction])
end

def shapes_in(mask)
  SHAPES.each_index.select { |shape| mask[shape] == 1 }
end

def fit_mask(direction, neighbors)
  others = shapes_in(neighbors)
  owns = SHAPES.each_index.select { |own| fits_any?(own, direction, others) }
  owns.sum { |own| 1 << own }
end

def fits_any?(own, direction, others)
  others.any? { |other| compatible?(own, direction, other) }
end

def fit_table(direction)
  (0...OBSTACLE * 2).map { |neighbors| fit_mask(direction, neighbors) }.freeze
end

def link_directions(shape)
  DIRECTIONS.each_index.select { |i| LINKS[shape].include?(DIRECTIONS[i]) }
end

UP, DOWN, LEFT, RIGHT = DIRECTIONS.map { |direction| fit_table(direction) }
LINK_DIRECTIONS = MASKS.first(6).each_index
                       .to_h { |shape| [MASKS[shape], link_directions(shape)] }
                       .freeze

def part1(text)
  first_answer(deduce(parse(text)))
end

def part2(text)
  second_answer(deduce(parse(text)))
end

def first_answer((cells, width))
  total_cost(cells, width)
end

def second_answer((cells, width))
  total_cost(repair(cells, width), width)
end

def deduce((cells, width))
  [settle(cells, width, interior(cells), blank(cells)).first, width]
end

def repair(cells, width)
  total = cells.each_byte.count { |mask| mask != OBSTACLE }
  chains = link_all(cells, width, total)
  chains && explore(cells, chains, width, total, 0)
end

def link_all(cells, width, total)
  forest = Array.new(cells.bytesize, -1)
  link(forest, cells, blank(cells), width, total, decided_in(cells))
end

def decided_in(cells)
  (0...cells.bytesize).select { |index| decided?(cells.getbyte(index)) }
end

def explore(cells, forest, width, total, from)
  pick = next_undecided(cells, from)
  pick ? branches(cells, forest, width, total, pick) : cells
end

def branches(cells, forest, width, total, pick)
  attempt = ->(bit) { advance(cells, forest, width, total, pick, bit) }
  masks_in(cells.getbyte(pick)).lazy.filter_map(&attempt).first
end

def advance(cells, forest, width, total, pick, bit)
  wave = [pick, *neighbors(cells, width, pick)]
  step(fixed(cells, pick, bit), width, forest, total, wave, cells)
    &.then { |settled, linked| explore(settled, linked, width, total, pick) }
end

def step(cells, width, forest, total, wave, known)
  settled, fresh = settle(cells, width, wave, known)
  linked = settled && link(forest, settled, known, width, total, fresh)
  [settled, linked] if linked
end

def settle(cells, width, wave, known = cells)
  work = cells.dup
  touched = drain(work, width, wave)
  [work, fresh(known, work, touched)] if touched
end

def drain(work, width, wave, seen = [])
  return seen if wave.empty?

  more = wave.flat_map { |index| narrow(work, width, index) || break }
  more && drain(work, width, more.uniq, seen.concat(wave))
end

def narrow(work, width, index)
  mask = refine(work, width, index)
  mask == work.getbyte(index) ? NONE : update(work, width, index, mask)
end

def update(work, width, index, mask)
  return if mask.zero?

  work.setbyte(index, mask)
  neighbors(work, width, index)
end

def refine(cells, width, index)
  cells.getbyte(index) &
    UP[cells.getbyte(index - width)] & DOWN[cells.getbyte(index + width)] &
    LEFT[cells.getbyte(index - 1)] & RIGHT[cells.getbyte(index + 1)]
end

def neighbors(cells, width, index)
  [-width, width, -1, 1].map { |step| index + step }
                        .reject { |other| cells.getbyte(other) == OBSTACLE }
end

def fresh(known, cells, touched)
  touched.uniq.select do |index|
    decided?(cells.getbyte(index)) && !decided?(known.getbyte(index))
  end
end

def link(forest, cells, known, width, total, fresh)
  edges(cells, known, width, fresh)
    .reduce(forest.dup) { |trees, (a, b)| trees && merge(trees, total, a, b) }
end

def edges(cells, known, width, fresh)
  steps = [-width, width, -1, 1]
  fresh.flat_map { |cell| cell_edges(cells, known, steps, cell) }
end

def cell_edges(cells, known, steps, cell)
  pairs = LINK_DIRECTIONS[cells.getbyte(cell)].map { [cell, cell + steps[_1]] }
  pairs.select { |_, other| ready?(cells, known, cell, other) }
end

def ready?(cells, known, cell, other)
  decided?(cells.getbyte(other)) &&
    (other < cell || decided?(known.getbyte(other)))
end

def merge(forest, total, a, b)
  ra = root(forest, a)
  rb = root(forest, b)
  ra == rb ? (forest if -forest[ra] == total) : join(forest, ra, rb)
end

def join(forest, a, b)
  small, large = forest[a] > forest[b] ? [a, b] : [b, a]
  forest[large] += forest[small]
  forest.tap { forest[small] = large }
end

def root(forest, node)
  node = forest[node] while forest[node] >= 0
  node
end

def next_undecided(cells, from)
  (from...cells.bytesize).find { |index| !single?(cells.getbyte(index)) }
end

def masks_in(mask)
  MASKS.select { |bit| mask & bit != 0 }
end

def fixed(cells, index, bit)
  cells.dup.tap { |copy| copy.setbyte(index, bit) }
end

def decided?(mask)
  mask != OBSTACLE && single?(mask)
end

def single?(mask)
  mask & (mask - 1) == 0
end

def interior(cells)
  (0...cells.bytesize).reject { |index| cells.getbyte(index) == OBSTACLE }
end

def blank(cells)
  [ANY_TRACE].pack('C') * cells.bytesize
end

def total_cost(cells, width)
  cells.each_byte.with_index.sum { |mask, i| cost(mask, *i.divmod(width)) }
end

def cost(mask, row, col)
  COSTS.fetch(mask, 0) * (row + 1000 * (col - 1))
end

def render(cells, width)
  rows = cells.bytes.each_slice(width).to_a[1..-2]
  rows.map { |row| "#{row[1..-2].map { |mask| glyph(mask) }.join}\n" }.join
end

def glyph(mask)
  single?(mask) ? SHAPES[mask.bit_length - 1] : '.'
end

def parse(text)
  rows = text.lines(chomp: true).map { |line| row_masks(line) }
  [padded(rows).pack('C*'), rows.first.size]
end

def row_masks(line)
  [OBSTACLE, *line.chars.map { |char| mask_of(char) }, OBSTACLE]
end

def padded(rows)
  wall = [OBSTACLE] * rows.first.size
  [wall, *rows, wall].flatten
end

def mask_of(char)
  char == '.' ? ANY_TRACE : 1 << SHAPES.index(char)
end

if $PROGRAM_NAME == __FILE__
  grid = deduce(parse(File.read(ARGV.first)))
  puts first_answer(grid), second_answer(grid)
end
