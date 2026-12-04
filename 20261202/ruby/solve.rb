COLORS = %w[r o y g b v].each_with_index.to_h.freeze
CYCLE_LENGTH = COLORS.size
START = 'r'.freeze

def part1(text)
  total_distance(parse(text))
end

def part2(text)
  total_distance(rearrange(parse(text)))
end

def total_distance(program)
  legs(program).sum { |from, to| distance(from, to) }
end

def legs(program)
  [START, *program].each_cons(2)
end

def distance(from, to)
  gap = position(to) - position(from)
  gap.positive? ? gap : gap + CYCLE_LENGTH
end

def parse(text)
  text.strip.chars
end

def rearrange(program)
  program.tally
         .sort_by { |color, _count| steps_behind_start(color) }
         .flat_map { |color, count| [color] * count }
end

def steps_behind_start(color)
  (position(START) - position(color)) % CYCLE_LENGTH
end

def position(color)
  COLORS.fetch(color)
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV[0])
  puts part1(text)
  puts part2(text)
end
