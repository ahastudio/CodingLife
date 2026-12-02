TOP_COUNT = 3

def part1(text)
  ids = text.split.map(&:to_i)

  most_frequent(ids, TOP_COUNT).reduce(:*)
end

def most_frequent(ids, count)
  counts = ids.tally
  top_counts = counts.max_by(count) { |_id, frequency| frequency }

  top_counts.map { |id, _frequency| id }
end

if $PROGRAM_NAME == __FILE__
  puts part1(File.read(ARGV[0]))
end
