# libaes_asm

AES encryption/decryption in assembly with C fallback.

## Directory Structure

```
libaes_asm/
├── src/           # C source files
│   ├── aes.c      # C implementation (fallback)
│   └── main.c     # Test program
├── include/       # Headers
│   └── aes.h      # Public API
├── asm/           # Assembly implementations
│   ├── aes.s      # x86-64 (AMD64) assembly
│   ├── aes32.s    # x86 (32-bit) assembly
│   └── aesarm.s   # ARM assembly
├── makefile       # Build system
└── dist/          # Build output (generated)
```

## Building

```bash
# Default: x86-64
make

# 32-bit x86
make ARCH=x86

# ARM
make ARCH=arm

# Clean
make clean
```

## Architecture Options

| ARCH    | Assembly File | CFLAGS      | Description          |
|---------|---------------|-------------|----------------------|
| x86_64  | aes.s         | (default)   | 64-bit x86 (AMD64)   |
| x86     | aes32.s       | -m32        | 32-bit x86 (i386)    |
| arm     | aesarm.s      |             | ARM (32-bit)         |

## API

```c
typedef struct AES_ctx {
    uint8_t RoundKey[176];
    uint8_t Iv[16];
} AES_ctx;

void AES_init_ctx(AES_ctx* ctx, const uint8_t* key);
void AES_init_ctx_iv(AES_ctx* ctx, const uint8_t* key, const uint8_t* iv);
void AES_ctx_set_iv(AES_ctx* ctx, const uint8_t* iv);
void AES_ECB_encrypt(AES_ctx* ctx, uint8_t* buf);
void AES_ECB_decrypt(AES_ctx* ctx, uint8_t* buf);
void AES_CBC_encrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length);
void AES_CBC_decrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length);
void AES_CTR_xcrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length);
```

## License

Abnormal General Software License v2 (ABGSLV2)
See `license.txt` for details.