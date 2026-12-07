require 'minitest/autorun'
require 'open3'

class AcceptanceTest < Minitest::Test
  def test_prints_answer_for_example_file
    output, status = Open3.capture2(
      'ruby', 'solve.rb', 'example.txt', chdir: __dir__
    )

    assert status.success?
    assert_equal "4268\n35332647\n", output
  end
end
