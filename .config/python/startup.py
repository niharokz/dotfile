# Python before 3.13 always writes ~/.python_history. This puts it into ~/.local/state.
def _history():
    import atexit, os, sys
    if sys.version_info >= (3, 13):
        return                              # reads PYTHON_HISTORY by itself
    try:
        import readline
    except ImportError:
        return
    path = os.environ.get("PYTHON_HISTORY") or os.path.expanduser("~/.local/state/python_history")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    try:
        readline.read_history_file(path)
    except OSError:
        pass
    if readline.get_current_history_length() == 0:
        readline.add_history("# history")   # not empty: else Python's own hook takes ~/.python_history
    readline.set_history_length(2000)
    atexit.register(readline.write_history_file, path)


_history()
del _history
