START_OFFSET = 100_000_000_000_000

def part1(text)
  seed, start, length = parse(text)
  password(seed, start, length)
end

def part2(text)
  seed, start, length = parse(text)
  password(seed, start + START_OFFSET, length)
end

def password(seed, start, length)
  (start...start + length).map { |position| letter_at(seed, position) }.join
end

def letter_at(seed, position)
  return seed[position - 1] if position <= seed.size

  letter_at(seed, source_position(seed.size, position))
end

def source_position(base, position)
  number = step_number(base, position)
  2 * number - (position - base - number * (number - 1) / 2)
end

def step_number(base, position)
  excess = position - base
  full = (Integer.sqrt(8 * excess + 1) - 1) / 2
  full * (full + 1) / 2 == excess ? full : full + 1
end

def parse(text)
  seed = text[/Seed: (\w+)/, 1]
  start, length = text.scan(/\d+/).map(&:to_i)
  [seed, start, length]
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV.first)
  puts part1(text)
  puts part2(text)
end
