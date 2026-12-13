
{
  pkgs,
  unstable,
  ...
}:

{
  programs.ncmpcpp = {
    enable = true;

    mpdMusicDir = "~/Music";

    settings = {
      ncmpcpp_directory = "~/.config/ncmpcpp";
      lyrics_directory = "~/.local/share/lyrics";
      follow_now_playing_lyrics = "yes";
      store_lyrics_in_song_dir = "no";
      ask_before_clearing_playlists = "no";
      song_list_format = "{$7{%c}|{%a}$9 $8-$9 }{%t}|{$8%f$9}$R{$3(%l)$9}";
      song_columns_list_format = "(7f)[green]{l} (20)[cyan]{c|a} (40)[]{t|f} (7f)[white]{n} (25)[red]{b}";
      song_status_format = "{{{%c}|{%a} - }{%t}{ [%b]}{ [%y]}}|{%f}";
      progressbar_color = "white";
      progressbar_elapsed_color = "white";
      playlist_display_mode = "classic";
      browser_display_mode = "classic";
      media_library_primary_tag = "album_artist";
      external_editor = "${unstable.vim}/bin/vim";
      use_console_editor = "yes";
    };

    bindings = [
      {
        command = "scroll_up";
        key = "k";
      }
      {
        command = "scroll_down";
        key = "j";
      }
      {
        command = "delete_playlist_items";
        key = "d";
      }
    ];
  };
}
