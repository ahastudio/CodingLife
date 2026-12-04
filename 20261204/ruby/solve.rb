UNKNOWN = '?'.freeze

def part1(text)
  parse(text).sum { |barcode| fewest_instructions(barcode) }
end

def part2(text)
  fewest_instructions(text.delete("\n"))
end

def fewest_instructions(barcode)
  colors = barcode.chars
  (1..colors.size).find { |count| printable_with?(count, colors) }
end

def printable_with?(count, colors)
  (0...count).all? { |slot| one_color?(slot_colors(colors, slot, count)) }
end

def slot_colors(colors, slot, count)
  colors.values_at(*(slot...colors.size).step(count))
end

def one_color?(colors)
  (colors - [UNKNOWN]).uniq.size <= 1
end

def parse(text)
  text.split
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV[0])
  puts part1(text)
  puts part2(text)
end
