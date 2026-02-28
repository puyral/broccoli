{ ... }:
{
  treefmt = {
    programs = {
      nixfmt.enable = true;
      just.enable = true;
      rustfmt.enable = true;
    };
  };
}
