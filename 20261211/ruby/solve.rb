ITEM_NUMBER = 2026
INFINITY = Float::INFINITY
PATTERN = Regexp.new(
  'acc = (?:acc \+ (?<add>-?\d+)|(?<sub>-?\d+) - acc)' \
  '(?: if acc (?<cmp>[<>]) (?<limit>-?\d+))?'
)
BOUNDS = {
  '<' => ->(limit) { -INFINITY...limit },
  '>' => ->(limit) { (limit + 1)...INFINITY }
}.freeze
EVERYTHING = ->(_) { -INFINITY...INFINITY }

def part1(text)
  run_program(parse(text), ITEM_NUMBER)
end

def part2(text)
  covered(inputs_for(parse(text), [ITEM_NUMBER, ITEM_NUMBER + 1]))
end

def covered(edges)
  edges.each_slice(2).sum { |start, stop| stop - start }
end

def parse(text)
  text.lines.map { |line| instruction(PATTERN.match(line)) }
end

def instruction(match)
  kind = match[:add] ? :add : :sub
  [kind, Integer(match[kind]), region_from(match[:cmp], match[:limit].to_i)]
end

def region_from(cmp, limit)
  BOUNDS.fetch(cmp, EVERYTHING).call(limit)
end

def run_program(program, acc)
  program.reduce(acc) { |value, instruction| step(value, instruction) }
end

def step(acc, (kind, operand, region))
  region.cover?(acc) ? apply(kind, operand, acc) : acc
end

def apply(kind, operand, acc)
  kind == :add ? acc + operand : operand - acc
end

def inputs_for(program, edges)
  program.reverse.reduce(edges) { |rest, ins| pull_back(rest, ins) }
end

def pull_back(edges, (kind, operand, region))
  inside = move_back(edges, region, kind, operand)
  join(before(edges, region), inside, after(edges, region))
end

def before(edges, region)
  clip(edges, -INFINITY, region.begin)
end

def after(edges, region)
  clip(edges, region.end, INFINITY)
end

def move_back(edges, region, kind, operand)
  image = clip(edges, *transform([region.begin, region.end], kind, operand))
  transform(image, *inverse(kind, operand))
end

def transform(edges, kind, operand)
  return edges.map { |edge| edge + operand } if kind == :add

  edges.reverse.map { |edge| operand + 1 - edge }
end

def inverse(kind, operand)
  [kind, kind == :add ? -operand : operand]
end

def clip(edges, low, high)
  inner = count_through(edges, low)
  outer = count_below(edges, high)
  [*(low if inner.odd?), *edges[inner...outer], *(high if outer.odd?)]
end

def count_through(edges, point)
  edges.bsearch_index { |edge| edge > point } || edges.size
end

def count_below(edges, point)
  edges.bsearch_index { |edge| edge >= point } || edges.size
end

def join(*parts)
  parts.reduce { |left, right| glue(left, right) }
end

def glue(left, right)
  left.last == right.first ? left[0...-1] + right.drop(1) : left + right
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV.fetch(0))
  puts part1(text), part2(text)
end
