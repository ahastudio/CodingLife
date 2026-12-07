require 'minitest/autorun'
require 'open3'

class AcceptanceTest < Minitest::Test
  ARGS = %w[7 1=11,20 2=10,22 3=12,20].freeze

  def test_prints_answer_for_example_file
    output, status = Open3.capture2(
      'ruby', 'solve.rb', 'example.txt', *ARGS, chdir: __dir__
    )

    assert status.success?
    assert_equal "6\n12,22\n", output
  end
end
