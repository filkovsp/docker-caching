import os

class BlahException(Exception):
    def __init__(self, message: str):
        self.message = message
        super().__init__(message)

def blah() -> str:
    blah = os.environ.get("BLAH")
    
    if not blah:
        raise BlahException(message="BLAH environment variable is not set")
    
    print(f"BLAH: {blah}")
    return f"BLAH: {blah}"
