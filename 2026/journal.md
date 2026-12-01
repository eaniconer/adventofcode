
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh

source $HOME/.local/bin/env

uv init --python 3.15
uv python install 3.15
uv add mojo

source .venv/bin/activate
mojo --version


mkdir -p day01 && touch day01/input.txt day01/sample.txt day01/solution.mojo

mojo day01/solution.mojo
```