import pytest
from unittest.mock import patch
from my_python_module import blah
from my_python_module.dymmy import BlahException

class TestBlah:
    def test_blah_env_set(self):
        with patch.dict("os.environ", {"BLAH": "test_value"}):
            result = blah()
        assert result == "BLAH: test_value"

    def test_blah_env_not_set(self):
        with patch.dict("os.environ", {}, clear=True):
            with pytest.raises(BlahException) as ex:
                blah()
            assert "BLAH environment variable is not set" in ex.value.message
