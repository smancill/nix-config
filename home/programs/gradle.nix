{
  pkgs,
  ...
}:

{
  programs.gradle = {
    enable = true;
    package = null;  # use wrapper

    settings = {
      "org.gradle.daemon" = true;
      "org.gradle.jvmargs" = "-Xms256m -Xmx256m -Duser.language=en -Duser.country=US";
      "org.gradle.console" = "verbose";
    };
  };

  home.packages = [
    pkgs.gradle-completion
  ];
}
