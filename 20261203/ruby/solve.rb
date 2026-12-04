TREE = '#'.freeze
GROUND = '.'.freeze
QUARTER_TURN = Complex::I

def part1(text)
  aligned_squares(row_masks(text))
end

def aligned_squares(masks)
  (1...masks.size).sum { |side| aligned_squares_of_side(masks, side) }
end

def aligned_squares_of_side(masks, side)
  row_pairs(masks, side).sum do |top, bottom|
    popcount(square_columns(top, bottom, side))
  end
end

def row_pairs(masks, side)
  masks.take(masks.size - side).zip(masks.drop(side))
end

def popcount(mask)
  mask.to_s(2).count('1')
end

def square_columns(top, bottom, side)
  paired_columns(top, side) & paired_columns(bottom, side)
end

def paired_columns(mask, side)
  mask & (mask >> side)
end

def row_masks(text)
  text.split.map { |row| row_mask(row) }
end

def row_mask(row)
  row.reverse.tr(TREE + GROUND, '10').to_i(2)
end

def part2(text)
  count_squares(tree_points(text))
end

def count_squares(trees)
  square_sides(trees).size
end

def square_sides(trees)
  lookup = trees.to_set

  rightward_sides(trees).select { |side| completes_square?(lookup, *side) }
end

def rightward_sides(trees)
  trees.combination(2).select { |from, to| rightward?(from, to) }
end

def rightward?(from, to)
  to.real > from.real && to.imag >= from.imag
end

def completes_square?(lookup, from, to)
  opposite = across(from, to)

  [from, to].all? { |corner| lookup.include?(corner + opposite) }
end

def across(from, to)
  (to - from) * QUARTER_TURN
end

def tree_points(text)
  text.split.each_with_index.flat_map { |row, y| row_trees(row, y) }
end

def row_trees(row, y)
  row.each_char.with_index.filter_map do |cell, x|
    Complex(x, y) if cell == TREE
  end
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV[0])
  puts part1(text)
  puts part2(text)
end
