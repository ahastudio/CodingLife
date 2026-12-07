require 'set'

PLACEMENTS = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }.freeze
TARGET_LIGHT = 2026
SIGNS = [1, -1].freeze
ORIENTATIONS = SIGNS.product(SIGNS)
                    .flat_map { |x, y| [[x, 0, 0, y], [0, x, y, 0]] }.freeze

def part1(text)
  graph = wiring(text)
  middle(graph, corners(graph))
end

def part2(text, light = TARGET_LIGHT, placements = PLACEMENTS)
  positions = grid_positions(wiring(text))
  orientation, offset = fit_orientation(positions, placements)
  shift(turn(positions[light], orientation), offset)
end

def fit_orientation(positions, placements)
  ORIENTATIONS.lazy.map { |o| [o, offset_for(positions, placements, o)] }
              .find { |_orientation, offset| offset }
end

def offset_for(positions, placements, orientation)
  anchors(positions, placements)
    .map { |from, to| difference(to, turn(from, orientation)) }
    .uniq.then { |offsets| offsets.first if offsets.one? }
end

def anchors(positions, placements)
  placements.map { |light, target| [positions[light], target] }
end

def turn((x, y), (a, b, c, d))
  [a * x + b * y, c * x + d * y]
end

def shift((x, y), (dx, dy))
  [x + dx, y + dy]
end

def difference((x, y), (other_x, other_y))
  [x - other_x, y - other_y]
end

def grid_positions(graph)
  near, across = reference_distances(graph)
  side = Integer.sqrt(graph.size) - 1
  near.to_h { |light, n| [light, coordinates(n, across[light], side)] }
end

def reference_distances(graph)
  origin, *others = corners(graph)
  near = distances_from(graph, origin)
  [near, distances_from(graph, adjacent_corner(near, others))]
end

def adjacent_corner(distances, corners)
  corners.min_by { |corner| distances[corner] }
end

def coordinates(near, across, side)
  x = (near - across + side) / 2
  [x, near - x]
end

def middle(graph, corners)
  maps = corners.map { |corner| distances_from(graph, corner) }
  graph.keys.find { |light| equidistant?(maps, light) }
end

def equidistant?(maps, light)
  maps.map { |distances| distances[light] }.uniq.one?
end

def corners(graph)
  graph.select { |_light, neighbors| neighbors.size == 2 }.keys
end

def distances_from(graph, start)
  rings(graph, start).each_with_index
                     .flat_map { |ring, distance| ring.product([distance]) }
                     .to_h
end

def rings(graph, start)
  Enumerator.produce([[start], Set[start]]) { |state| widen(graph, *state) }
            .lazy.map(&:first).take_while(&:any?).to_a
end

def widen(graph, ring, seen)
  fresh = unseen(ring.flat_map { |light| graph[light] }, seen)
  [fresh, seen | fresh]
end

def unseen(lights, seen)
  lights.uniq.reject { |light| seen.include?(light) }
end

def wiring(text)
  both_ways(links(text)).group_by(&:first)
                        .transform_values { |pairs| neighbors_of(pairs) }
end

def both_ways(links)
  links.flat_map { |a, b| [[a, b], [b, a]] }
end

def neighbors_of(pairs)
  pairs.map(&:last).uniq.sort
end

def links(text)
  text.lines.flat_map { |line| line_links(line) }
end

def line_links(line)
  light, neighbors = line.strip.split('-')
  neighbors.split(',').map { |neighbor| [light.to_i, neighbor.to_i] }
end

def options(args)
  args.empty? ? [TARGET_LIGHT, PLACEMENTS] : parse_options(args)
end

def parse_options(args)
  light, *placements = args
  [light.to_i, placements.to_h { |placement| parse_placement(placement) }]
end

def parse_placement(placement)
  light, point = placement.split('=')
  [light.to_i, point.split(',').map(&:to_i)]
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV.first)
  puts part1(text)
  puts part2(text, *options(ARGV.drop(1))).join(',')
end
