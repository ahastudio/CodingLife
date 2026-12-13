LIMIT = 80
BODY_LIMIT = 5
AIM = 3
HEADINGS = ['## 문제 분석', '### 입력', '### Part 1', '### Part 2', '### 접근',
            '### 효율', '## 풀이', 'input.txt'].freeze
RESERVED = %w[run name assert refute skip pass fail flunk].freeze
SLIPS = { /^\s*#(?!!)/ => 'comment', /^\s*end\./ => 'end.method chain',
          /^(class|def main\b)/ => 'class or main' }.freeze

def width(line)
  line.each_char.sum { |char| char.ord >= 0x1100 ? 2 : 1 }
end

def long_lines(path)
  File.readlines(path, chomp: true).each_with_index
      .select { |line, _| width(line) > LIMIT }
      .map { |_, index| "#{path}:#{index + 1}: over #{LIMIT} columns" }
end

def untidy(path)
  lines = File.readlines(path)
  trailing = lines.each_index.select { |i| lines[i].match?(/[ \t]+\n\z/) }
  missing = lines.last&.end_with?("\n") ? [] : ["#{path}: no final newline"]
  trailing.map { |i| "#{path}:#{i + 1}: trailing whitespace" } + missing
end

def methods_of(path)
  File.read(path).scan(/^def (\w+[?!]?).*?\n(.*?)^end$/m)
end

def long_methods(path)
  methods_of(path)
    .select { |_, body| body.lines.count { |l| !l.strip.empty? } > BODY_LIMIT }
    .map { |name, _| "#{path}: #{name} has more than #{BODY_LIMIT} lines" }
end

def long_aim_notes(path)
  methods_of(path)
    .select { |_, body| body.lines.count { |l| !l.strip.empty? } > AIM }
    .map { |name, _| "note: #{path}: #{name} is over #{AIM} lines" }
end

def reserved_names(path)
  names = methods_of(path).map(&:first) & RESERVED
  names.map { |name| "#{path}: #{name} clashes with Minitest" }
end

def style_slips(path)
  File.readlines(path).each_with_index.flat_map do |line, index|
    SLIPS.select { |pattern, _| line.match?(pattern) }
         .map { |_, slip| "#{path}:#{index + 1}: #{slip}" }
  end
end

def test_names(test)
  File.read(test).scan(/def test_(\w+)/).flatten
end

def tests_for(name, tests)
  tests.select { |t| t == name || t.start_with?("#{name}_") }
end

def untested(solve, test)
  names = methods_of(solve).map { |name, _| name.delete('?!') }
  names.select { |name| tests_for(name, test_names(test)).empty? }
       .map { |name| "#{test}: no test for #{name}" }
end

def misordered(solve, test)
  names = methods_of(solve).map { |name, _| name.delete('?!') }
  indexes = test_names(test).map { |t| names.index { |n| t.start_with?(n) } }
  seen = indexes.compact
  seen == seen.sort ? [] : ["#{test}: test order differs from method order"]
end

def missing_sections(readme)
  HEADINGS.reject { |heading| File.read(readme).include?(heading) }
          .map { |heading| "#{readme}: missing section #{heading}" }
end

def warnings(path)
  `ruby -wc #{path} 2>&1`.lines.reject { |line| line.start_with?('Syntax OK') }
                         .map { |line| "#{path}: #{line.strip}" }
end

def test_naming(folder)
  solve, test = %w[solve.rb solve_test.rb].map { |n| File.join(folder, n) }
  untested(solve, test) + misordered(solve, test)
end

def file_problems(path)
  extra = path.end_with?('.rb') ? warnings(path) : []
  long_lines(path) + untidy(path) + extra
end

def check(folder, strict)
  paths = Dir[File.join(folder, '*.rb')] + [File.join(folder, 'README.md')]
  solve = File.join(folder, 'solve.rb')
  paths.flat_map { |path| file_problems(path) } + long_methods(solve) +
    reserved_names(solve) +
    style_slips(solve) + (strict ? test_naming(folder) : []) +
    missing_sections(File.join(folder, 'README.md'))
end

strict = ARGV.delete('--tests')
problems = ARGV.flat_map { |folder| check(folder, strict) }
notes = ARGV.flat_map { |folder| long_aim_notes(File.join(folder, 'solve.rb')) }
puts problems.empty? ? 'ok' : problems
puts notes
exit(problems.empty? ? 0 : 1)
