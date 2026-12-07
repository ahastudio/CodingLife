NUMBER = '([-+]?\d+)'.freeze
PATTERNS = {
  /\A(\w+) is at #{NUMBER},#{NUMBER}\z/ => :at_equation,
  /\A(\w+) is #{NUMBER},#{NUMBER} from (\w+)\z/ => :offset_equation,
  /\A(\w+) is between (\w+) and (\w+)\z/ => :between_equation
}.freeze

def part1(text)
  coordinates(locate('SHOVEL', solve(equations(text))))
end

def part2(text)
  coordinates(locate('X', solve(equations(text))))
end

def coordinates(point)
  [point.real, point.imaginary].map { |value| exact(value) }
end

def exact(number)
  number.denominator == 1 ? number.to_i : number
end

def locate(name, solved)
  terms, point = solved.fetch(name)
  point if terms.size == 1
end

def solve(equations)
  equations.reduce({}) { |solved, equation| add(solved, equation) }
end

def add(solved, equation)
  reduced = substitute(equation, solved)
  reduced.first.empty? ? solved : insert(solved, reduced)
end

def substitute(equation, solved)
  known_terms(equation, solved).reduce(equation) do |result, (name, factor)|
    combine(result, factor, solved[name])
  end
end

def known_terms(equation, solved)
  equation.first.slice(*solved.keys)
end

def insert(solved, equation)
  name, factor = equation.first.first
  row = scale(equation, 1 / factor)
  eliminate(solved, name, row).merge(name => row)
end

def eliminate(solved, name, row)
  solved.transform_values { |pivot| free_of(pivot, name, row) }
end

def free_of(equation, name, row)
  factor = coefficient(equation, name)
  factor.zero? ? equation : combine(equation, factor, row)
end

def coefficient(equation, name)
  equation.first.fetch(name, 0r)
end

def combine(equation, factor, other)
  terms = merge_terms(equation.first, other.first, factor)
  [terms, equation.last - factor * other.last]
end

def merge_terms(terms, other_terms, factor)
  scaled = other_terms.transform_values { |value| -factor * value }
  terms.merge(scaled) { |_name, a, b| a + b }.reject { |_name, c| c.zero? }
end

def scale(equation, factor)
  [equation.first.transform_values { |c| c * factor }, equation.last * factor]
end

def equations(text)
  text.lines.filter_map { |line| equation(line.strip) }
end

def equation(line)
  pattern, kind = PATTERNS.find { |regex, _kind| regex.match?(line) }
  send(kind, *line.match(pattern).captures) if pattern
end

def at_equation(name, x, y)
  [{ name => 1r }, Complex(x.to_r, y.to_r)]
end

def offset_equation(name, dx, dy, base)
  [{ name => 1r, base => -1r }, Complex(dx.to_r, dy.to_r)]
end

def between_equation(name, from, to)
  [{ name => 2r, from => -1r, to => -1r }, 0r]
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV.first)
  puts part1(text).join(',')
  puts part2(text).join(',')
end
