{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1"; # drive name
    content = {
      type = "gpt"; # partition table format
      partitions = {
        ESP = {
          priority = 1; # created first -> p1
          size = "1G";
          type = "EF00"; # EFI System Partition
          content = {
            type = "filesystem";
            format = "vfat";
            extraArgs = [
              "-F"
              "32"
              "-n"
              "boot"
            ];
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          priority = 2; # -> p2
          end = "-4G"; # fill disk except for this amount. left for swap to claim.
          content = {
            type = "filesystem";
            format = "ext4";
            extraArgs = [
              "-L"
              "nixos"
            ];
            mountpoint = "/";
          };
        };
        swap = {
          size = "100%"; # whatever is left (the last X GiB) -> p3
          content = {
            type = "swap";
            extraArgs = [
              "-L"
              "swap"
            ];
          };
        };
      };
    };
  };
}
