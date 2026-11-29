import json

import pytest

from compiler.toolchain import assemble


@pytest.fixture
def program(tmp_path):
    def build(text):
        source = tmp_path / 'kernel.s'
        source.write_text('.text\n' + text)
        return assemble(source, tmp_path / 'kernel')
    return build


@pytest.fixture
def sample(tmp_path):
    def load(name):
        from pathlib import Path
        source = Path('kernels') / ('arithmetic.s' if name == 'arithmetic' else f'{name}/{name}.s')
        return assemble(source, tmp_path / name), json.loads(source.with_suffix('.json').read_text())
    return load
