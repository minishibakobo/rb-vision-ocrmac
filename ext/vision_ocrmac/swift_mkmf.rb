# frozen_string_literal: true
#
# Vendored from the swift_gem scaffold; do not edit by hand.
# The extension must build without swift_gem on the load path.

require "mkmf"
require_relative "swift_version_check"

module SwiftGem
  module Mkmf
    extend ::MakeMakefile

    DEFAULT_BUILDER = lambda do |package, source_dir|
      ok = system("xcrun", "swift", "build", "-c", "release", "--package-path", source_dir)
      raise "swift build failed for package #{package.inspect}" unless ok

      build_dir = File.expand_path(".build", source_dir)
      [File.join(build_dir, "release"), File.join(build_dir, "out/Intermediates.noindex/GeneratedModuleMaps")]
    end

    def self.create_swift_makefile(target, package:, source_dir:, builder: DEFAULT_BUILDER,
                                   swift_version_probe: SwiftVersionCheck.method(:default_probe))
      SwiftVersionCheck.call!(prober: swift_version_probe)
      lib_dir, header_dir = builder.call(package, source_dir)
      $CFLAGS  << " -I#{header_dir}"
      $LDFLAGS << " -Wl,-rpath,#{lib_dir} -L#{lib_dir} -l#{package}"
      create_makefile(target)
    end
  end
end
