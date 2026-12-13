# frozen_string_literal: true

require 'rbconfig'
require_relative 'minibwa/version'
require 'minibwa/minibwa'

require_relative 'minibwa/options'
require_relative 'minibwa/index'
require_relative 'minibwa/hit'
require_relative 'minibwa/sam'

module Minibwa
  extension_path = $LOAD_PATH.resolve_feature_path('minibwa/minibwa').last
  CLI_PATH = File.join(File.dirname(extension_path), "minibwa-cli#{RbConfig::CONFIG.fetch('EXEEXT')}").freeze
  private_constant :CLI_PATH

  # Runs the bundled CLI with the caller's standard streams and returns its exit status.
  # Each argument is passed as one argv item. --version is an alias for version.
  def self.execute(*arguments)
    arguments = ['version'] if arguments == ['--version']

    pid = Process.spawn([CLI_PATH, 'minibwa'], *arguments)
    _, status = Process.wait2(pid)
    status.exitstatus || 128 + status.termsig
  end
end
