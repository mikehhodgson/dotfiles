# Omarchy

## Folio SMB Bookmarks

The plugin keeps bookmarked SMB shares and folders visible under **Servers** even when they’re unmounted. Clicking one asks Folio to mount and open it.

The plugin files live in [`.folio-plugins/smb-bookmarks/`](.folio-plugins/smb-bookmarks/). Inside this package, `.local/share/folio/plugins/smb-bookmarks` is an explicit symlink to that directory. Stow links that entry into your home directory with `--no-folding` in effect.

Folio resolves the directory symlink and finds the manifest and executable together. With individual file symlinks, Folio rejects the executable because it resolves outside the plugin directory. The package ignore rules keep `.folio-plugins/` and this README in the repo.
