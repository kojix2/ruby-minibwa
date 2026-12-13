# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rake/clean'
require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.libs << 'lib'
  t.test_files = FileList['test/**/*_test.rb']
end

require 'rake/extensiontask'

task build: :compile

GEMSPEC = Gem::Specification.load('minibwa.gemspec')

extension = Rake::ExtensionTask.new('minibwa', GEMSPEC) do |ext|
  ext.lib_dir = 'lib/minibwa'
end

cli_path = File.join(extension.lib_dir, "minibwa-cli#{RbConfig::CONFIG.fetch('EXEEXT')}")
native_task = "native:#{extension.name}:#{extension.platform}"
if Rake::Task.task_defined?(native_task)
  # rake-compiler stages the shared library; add the executable to the native gem too.
  staged_cli = File.join(extension.tmp_dir, extension.platform, 'stage', cli_path)
  file staged_cli => 'compile:minibwa' do
    cp cli_path, staged_cli
  end
  task native_task => staged_cli
end

CLEAN.include(
  'tmp', 'Makefile', 'mkmf.log',
  'ext/minibwa/Makefile', 'ext/minibwa/mkmf.log',
  cli_path, 'ext/minibwa/minibwa-cli{,.exe}',
  'lib/minibwa/minibwa.{so,bundle,dll}',
  'test/fixtures/*.{l2b,mbw,bwt,pac,fai}'
)
CLOBBER.include('pkg', 'checksums', 'doc', '.yardoc')

task default: %i[clean compile test]
