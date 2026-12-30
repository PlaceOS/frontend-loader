# Crystal lang attempts to set permissions after copy
# remove after https://github.com/crystal-lang/crystal/pull/15510 merged
require "file"

class File < IO::FileDescriptor
  def self.copy(src : String | Path, dst : String | Path) : Nil
    open(src) do |source|
      open(dst, "wb") do |destination|
        IO.copy(source, destination)
        destination.flush # need to flush in case permissions are read-only

        # Set the permissions after the content is written in case src permissions is read-only
        destination.chmod(source.info.permissions) rescue nil
      end
    end
  end
end
