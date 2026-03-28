# !/bin/bash

# set -euo pipefail

echo ~~~~~~~~~~~~~~~~~~
echo "running python-module:"
uv run -m my_python_module
echo
echo "running tests for python-module with pytest:"
uv run -m pytest -s tests/my_python_module
# more simple command: uv run pytest
echo
echo "Node.js test:"
cd tests/e2e && \
 npm run -s test:dummy