# LS_COLORS: file colors for bash tab completion (and anything else that reads
# LS_COLORS, such as GNU ls, fd, tree).
#
# Sourced from ~/.bashrc (install.sh adds the line). Omarchy's inputrc already
# sets `colored-stats on`, but readline needs LS_COLORS to know which color to
# use; without it every completion is plain grey.
#
# The values mirror what eza (Omarchy's `ls`) shows by default, plus the
# directory color from eza/theme.yml, so a name has the same color in `ls`
# and in the completion list. Codes are ANSI: they follow the terminal palette
# of the Omarchy theme. eza also honours LS_COLORS, and these values match its
# defaults, so `ls` output is unchanged.

__ls_colors=(
  # File kinds
  "di=1;38;2;221;238;204" # directory: bold #ddeecc (as in eza/theme.yml)
  "ex=1;32"               # executable: bold green
  "ln=36"                 # symlink (broken ones too): cyan
  "pi=33"                 # named pipe: yellow
  "so=1;31"               # socket: bold red
  "bd=1;33" "cd=1;33"     # block / character device: bold yellow
)

# __ls_ext <code> <ext...>: one "*.<ext>=<code>" entry per extension
__ls_ext() {
  local code=$1 ext
  shift
  for ext in "$@"; do __ls_colors+=("*.$ext=$code"); done
}

__ls_ext "1;33" c cc cpp cxx h hh hpp hxx rs go py rb js jsx ts tsx lua java kt \
  swift zig cs css scss sass less vue svelte                       # source code
__ls_ext "33" o a so ko class pyc pyo elc hi zwc                   # compiled
__ls_ext "35" png jpg jpeg gif bmp tif tiff webp svg ico heic avif xpm eps raw # images
__ls_ext "1;35" mp4 mkv mov avi webm wmv flv m4v mpg mpeg          # video
__ls_ext "36" mp3 ogg m4a opus aac wma                             # audio
__ls_ext "1;36" flac wav alac ape                                  # lossless audio
__ls_ext "32" pdf doc docx odt ods odp xls xlsx ppt pptx rtf epub djvu # documents
__ls_ext "1;32" gpg pgp asc sig enc p12 pfx                        # crypto
__ls_ext "31" zip tar gz tgz xz txz bz2 tbz zst lz lz4 lzma 7z rar iso dmg \
  deb rpm cpio                                                     # archives
__ls_ext "2" tmp bak swp swo                                       # temporary

# Build files, matched by name
__ls_colors+=("*Makefile=1;4;33" "*CMakeLists.txt=1;4;33" "*Dockerfile=1;4;33")

LS_COLORS="$(IFS=:; echo "${__ls_colors[*]}")"
export LS_COLORS
unset -v __ls_colors
unset -f __ls_ext
