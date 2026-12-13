# frozen_string_literal: true

require 'open3'
require 'test_helper'

class MinibwaTest < Test::Unit::TestCase
  test 'VERSION' do
    assert do
      ::Minibwa.const_defined?(:VERSION)
    end
  end

  test 'Error is a StandardError' do
    assert_operator(Minibwa::Error, :<, StandardError)
  end

  test 'public classes are defined' do
    %i[Options Index Buffer Hit].each do |name|
      assert(Minibwa.const_defined?(name), "expected Minibwa::#{name}")
    end
  end

  test 'execute shows the bundled version' do
    version, stderr, status = execute_cli('version')
    assert_predicate(status, :success?, stderr)
    assert_match(/\A\d+\.\d+[^\s]*\r?\n\z/, version)

    stdout, stderr, status = execute_cli('--version')
    assert_predicate(status, :success?, stderr)
    assert_equal(version, stdout)
  end

  test 'execute preserves arguments and returns the CLI failure status' do
    _, stderr, status = execute_cli('unknown command')
    assert_equal(1, status.exitstatus)
    assert_includes(stderr, "unknown command 'unknown command'")
  end

  private

  def execute_cli(*arguments)
    Open3.capture3(RbConfig.ruby, '-I', File.expand_path('../lib', __dir__), '-rminibwa',
                   '-e', 'exit Minibwa.execute(*ARGV)', '--', *arguments)
  end
end
