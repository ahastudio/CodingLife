TOP_COUNT = 3

def part1(text)
  ids = text.split.map(&:to_i)

  most_frequent(ids, TOP_COUNT).reduce(:*)
end

def part2(text)
  ids = text.split.map(&:to_i)

  least_frequent(ids, TOP_COUNT).reduce(:*)
end

def most_frequent(ids, count)
  counts = ids.tally
  top_counts = counts.max_by(count) { |_id, frequency| frequency }

  top_counts.map { |id, _frequency| id }
end

def least_frequent(ids, count)
  counts = ids.tally
  bottom_counts = counts.min_by(count) { |_id, frequency| frequency }

  bottom_counts.map { |id, _frequency| id }
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV[0])
  puts part1(text)
  puts part2(text)
end
