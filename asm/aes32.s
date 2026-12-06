.intel_syntax noprefix
.text

# ============================================================
# 32-bit x86 AES Implementation
# Calling convention: cdecl (Linux) / stdcall (Windows)
# Parameters passed on stack
# ============================================================

# ----- KeyExpansion(ctx, key) -----
# void KeyExpansion(uint8_t* ctx, const uint8_t* key)
# Stack: [esp+4] = ctx, [esp+8] = key
.def	KeyExpansion;	.scl	3;	.type	32;	.endef
KeyExpansion:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # key (src)
	mov	edi, [ebp+12]     # ctx->RoundKey (dst)
	xor	eax, eax

.copy_initial_key:
	mov	bl, [esi+eax]
	mov	[edi+eax], bl
	mov	bl, [esi+eax+1]
	mov	[edi+eax+1], bl
	mov	bl, [esi+eax+2]
	mov	[edi+eax+2], bl
	mov	bl, [esi+eax+3]
	mov	[edi+eax+3], bl
	add	eax, 4
	cmp	eax, 16
	jne	.copy_initial_key

	mov	ecx, 4            # round counter
	lea	esi, sbox
	lea	ebx, Rcon

.expand_loop:
	movzx	eax, BYTE PTR [edi+12]
	movzx	edx, BYTE PTR [edi+13]
	movzx	ebp, BYTE PTR [edi+14]
	movzx	esi, BYTE PTR [edi+15]

	test	cl, 3
	jne	.no_schedule_core

	mov	al, [esi+edx]     # sbox[edx]
	mov	dl, [esi+ebp]     # sbox[ebp]
	mov	bl, [esi+esi]     # sbox[esi]
	mov	bh, [esi+eax]     # sbox[eax]

	mov	eax, ecx
	shr	eax, 2
	xor	al, [ebx+eax]     # Rcon[ecx/4]
	mov	[edi+12], al
	mov	[edi+13], dl
	mov	[edi+14], bl
	mov	[edi+15], bh
	jmp	.schedule_done

.no_schedule_core:
	mov	[edi+12], al
	mov	[edi+13], dl
	mov	[edi+14], bl
	mov	[edi+15], bh

.schedule_done:
	xor	eax, [edi]
	xor	edx, [edi+1]
	xor	ebp, [edi+2]
	xor	esi, [edi+3]
	mov	[edi+16], al
	mov	[edi+17], dl
	mov	[edi+18], bl
	mov	[edi+19], bh

	xor	eax, [edi+4]
	xor	edx, [edi+5]
	xor	ebp, [edi+6]
	xor	esi, [edi+7]
	mov	[edi+20], al
	mov	[edi+21], dl
	mov	[edi+22], bl
	mov	[edi+23], bh

	xor	eax, [edi+8]
	xor	edx, [edi+9]
	xor	ebp, [edi+10]
	xor	esi, [edi+11]
	mov	[edi+24], al
	mov	[edi+25], dl
	mov	[edi+26], bl
	mov	[edi+27], bh

	xor	eax, [edi+12]
	xor	edx, [edi+13]
	xor	ebp, [edi+14]
	xor	esi, [edi+15]
	mov	[edi+28], al
	mov	[edi+29], dl
	mov	[edi+30], bl
	mov	[edi+31], bh

	add	edi, 16
	inc	ecx
	cmp	ecx, 44
	jne	.expand_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- AddRoundKey(state, roundKey, round) -----
# void AddRoundKey(uint8_t* state, uint8_t* roundKey, int round)
# Stack: [esp+4] = state, [esp+8] = roundKey, [esp+12] = round
.def	AddRoundKey;	.scl	3;	.type	32;	.endef
AddRoundKey:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	mov	edi, [ebp+12]     # roundKey
	mov	ecx, [ebp+16]     # round

	shl	ecx, 4            # round * 16
	add	edi, ecx          # roundKey + round*16

	xor	eax, eax
.round_loop:
	mov	bl, [esi+eax]
	xor	bl, [edi+eax]
	mov	[esi+eax], bl
	inc	eax
	cmp	eax, 16
	jne	.round_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- xtime(x) -----
# uint8_t xtime(uint8_t x)
# Stack: [esp+4] = x
.def	xtime;	.scl	3;	.type	32;	.endef
xtime:
	push	ebp
	mov	ebp, esp
	mov	al, [ebp+8]
	mov	cl, al
	add	al, al
	sar	cl, 7
	and	cl, 27
	xor	al, cl
	pop	ebp
	ret

# ----- SubBytes(state) -----
# void SubBytes(uint8_t* state)
# Stack: [esp+4] = state
.def	SubBytes;	.scl	3;	.type	32;	.endef
SubBytes:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	lea	edi, sbox

	xor	eax, eax
.sub_loop:
	mov	bl, [esi+eax]
	mov	bl, [edi+ebx]
	mov	[esi+eax], bl
	inc	eax
	cmp	eax, 16
	jne	.sub_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- InvSubBytes(state) -----
# void InvSubBytes(uint8_t* state)
# Stack: [esp+4] = state
.def	InvSubBytes;	.scl	3;	.type	32;	.endef
InvSubBytes:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	lea	edi, rsbox

	xor	eax, eax
.inv_sub_loop:
	mov	bl, [esi+eax]
	mov	bl, [edi+ebx]
	mov	[esi+eax], bl
	inc	eax
	cmp	eax, 16
	jne	.inv_sub_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- ShiftRows(state) -----
# void ShiftRows(uint8_t* state)
# Stack: [esp+4] = state
.def	ShiftRows;	.scl	3;	.type	32;	.endef
ShiftRows:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state

	# Row 1: shift left by 1
	mov	al, [esi+1]
	mov	bl, [esi+5]
	mov	cl, [esi+9]
	mov	dl, [esi+13]
	mov	[esi+1], bl
	mov	[esi+5], cl
	mov	[esi+9], dl
	mov	[esi+13], al

	# Row 2: shift left by 2
	mov	al, [esi+2]
	mov	bl, [esi+10]
	mov	cl, [esi+6]
	mov	dl, [esi+14]
	mov	[esi+2], cl
	mov	[esi+10], dl
	mov	[esi+6], al
	mov	[esi+14], bl

	# Row 3: shift left by 3
	mov	al, [esi+3]
	mov	bl, [esi+15]
	mov	cl, [esi+11]
	mov	dl, [esi+7]
	mov	[esi+3], dl
	mov	[esi+15], al
	mov	[esi+11], bl
	mov	[esi+7], cl

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- InvShiftRows(state) -----
# void InvShiftRows(uint8_t* state)
# Stack: [esp+4] = state
.def	InvShiftRows;	.scl	3;	.type	32;	.endef
InvShiftRows:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state

	# Row 1: shift right by 1
	mov	al, [esi+1]
	mov	bl, [esi+5]
	mov	cl, [esi+9]
	mov	dl, [esi+13]
	mov	[esi+1], dl
	mov	[esi+5], al
	mov	[esi+9], bl
	mov	[esi+13], cl

	# Row 2: shift right by 2
	mov	al, [esi+2]
	mov	bl, [esi+10]
	mov	cl, [esi+6]
	mov	dl, [esi+14]
	mov	[esi+2], cl
	mov	[esi+10], dl
	mov	[esi+6], al
	mov	[esi+14], bl

	# Row 3: shift right by 3
	mov	al, [esi+3]
	mov	bl, [esi+15]
	mov	cl, [esi+11]
	mov	dl, [esi+7]
	mov	[esi+3], bl
	mov	[esi+15], cl
	mov	[esi+11], dl
	mov	[esi+7], al

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- MixColumns(state) -----
# void MixColumns(uint8_t* state)
# Stack: [esp+4] = state
.def	MixColumns;	.scl	3;	.type	32;	.endef
MixColumns:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	xor	ecx, ecx

.mix_col_loop:
	mov	al, [esi+ecx]
	mov	bl, [esi+ecx+1]
	mov	cl, [esi+ecx+2]
	mov	dl, [esi+ecx+3]

	# xtime of each
	mov	ah, al
	add	ah, ah
	sar	al, 7
	and	al, 27
	xor	ah, al

	mov	bh, bl
	add	bh, bh
	sar	bl, 7
	and	bl, 27
	xor	bh, bl

	mov	ch, cl
	add	ch, ch
	sar	cl, 7
	and	cl, 27
	xor	ch, cl

	mov	dh, dl
	add	dh, dh
	sar	dl, 7
	and	dl, 27
	xor	dh, dl

	# Mix
	mov	[esi+ecx], ah
	xor	[esi+ecx], bh
	xor	[esi+ecx], cl
	xor	[esi+ecx], dl

	mov	[esi+ecx+1], al
	xor	[esi+ecx+1], bh
	xor	[esi+ecx+1], ch
	xor	[esi+ecx+1], dl

	mov	[esi+ecx+2], al
	xor	[esi+ecx+2], bl
	xor	[esi+ecx+2], ch
	xor	[esi+ecx+2], dh

	mov	[esi+ecx+3], al
	xor	[esi+ecx+3], bl
	xor	[esi+ecx+3], cl
	xor	[esi+ecx+3], dh

	add	ecx, 4
	cmp	ecx, 16
	jne	.mix_col_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- InvMixColumns(state) -----
# void InvMixColumns(uint8_t* state)
# Stack: [esp+4] = state
.def	InvMixColumns;	.scl	3;	.type	32;	.endef
InvMixColumns:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	xor	ecx, ecx

.inv_mix_col_loop:
	mov	al, [esi+ecx]
	mov	bl, [esi+ecx+1]
	mov	cl, [esi+ecx+2]
	mov	dl, [esi+ecx+3]

	# Compute 0x0e * al, 0x0b * bl, 0x0d * cl, 0x09 * dl etc.
	# Using xtime multiple times
	push	eax
	push	ebx
	push	ecx
	push	edx

	# eax = xtime(xtime(xtime(al))) etc.
	call	xtime_ebx
	call	xtime_ecx
	call	xtime_edx
	call	xtime_eax

	pop	edx
	pop	ecx
	pop	ebx
	pop	eax

	add	ecx, 4
	cmp	ecx, 16
	jne	.inv_mix_col_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# Helper: xtime in ebx
xtime_ebx:
	mov	al, bl
	add	al, al
	sar	bl, 7
	and	bl, 27
	xor	al, bl
	mov	bl, al
	ret

xtime_ecx:
	mov	al, cl
	add	al, al
	sar	cl, 7
	and	cl, 27
	xor	al, cl
	mov	cl, al
	ret

xtime_edx:
	mov	al, dl
	add	al, al
	sar	dl, 7
	and	dl, 27
	xor	al, dl
	mov	dl, al
	ret

xtime_eax:
	mov	cl, al
	add	al, al
	sar	cl, 7
	and	cl, 27
	xor	al, cl
	ret

# ----- Cipher(state, roundKey) -----
# void Cipher(uint8_t* state, uint8_t* roundKey)
# Stack: [esp+4] = state, [esp+8] = roundKey
.def	Cipher;	.scl	3;	.type	32;	.endef
Cipher:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	mov	edi, [ebp+12]     # roundKey

	push	esi
	push	edi
	push	dword 0
	call	AddRoundKey
	add	esp, 12

	mov	ecx, 1
.round_loop:
	push	esi
	call	SubBytes
	add	esp, 4

	push	esi
	call	ShiftRows
	add	esp, 4

	cmp	ecx, 10
	je	.final_round

	push	esi
	call	MixColumns
	add	esp, 4

.final_round:
	push	esi
	push	edi
	push	ecx
	call	AddRoundKey
	add	esp, 12

	inc	ecx
	cmp	ecx, 11
	jne	.round_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ----- InvCipher(state, roundKey) -----
# void InvCipher(uint8_t* state, uint8_t* roundKey)
# Stack: [esp+4] = state, [esp+8] = roundKey
.def	InvCipher;	.scl	3;	.type	32;	.endef
InvCipher:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	esi, [ebp+8]      # state
	mov	edi, [ebp+12]     # roundKey

	push	esi
	push	edi
	push	dword 10
	call	AddRoundKey
	add	esp, 12

	mov	ecx, 9
.inv_round_loop:
	push	esi
	call	InvShiftRows
	add	esp, 4

	push	esi
	call	InvSubBytes
	add	esp, 4

	push	esi
	push	edi
	push	ecx
	call	AddRoundKey
	add	esp, 12

	test	ecx, ecx
	je	.inv_final_round

	push	esi
	call	InvMixColumns
	add	esp, 4

.inv_final_round:
	dec	ecx
	jns	.inv_round_loop

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ============================================================
# Public API Functions (matching C declarations)
# ============================================================

# void AES_init_ctx(AES_ctx* ctx, const uint8_t* key)
.globl	AES_init_ctx
.def	AES_init_ctx;	.scl	2;	.type	32;	.endef
AES_init_ctx:
	push	ebp
	mov	ebp, esp
	push	ebx
	mov	ebx, [ebp+8]      # ctx
	mov	eax, [ebp+12]     # key
	push	eax
	push	ebx
	call	KeyExpansion
	add	esp, 8
	pop	ebx
	pop	ebp
	ret

# void AES_init_ctx_iv(AES_ctx* ctx, const uint8_t* key, const uint8_t* iv)
.globl	AES_init_ctx_iv
.def	AES_init_ctx_iv;	.scl	2;	.type	32;	.endef
AES_init_ctx_iv:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	ebx, [ebp+8]      # ctx
	mov	eax, [ebp+12]     # key
	mov	ecx, [ebp+16]     # iv

	push	eax
	push	ebx
	call	KeyExpansion
	add	esp, 8

	# Copy IV
	mov	esi, ecx
	mov	edi, ebx
	add	edi, 176          # RoundKey size
	mov	ecx, 16
	rep	movsb

	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# void AES_ctx_set_iv(AES_ctx* ctx, const uint8_t* iv)
.globl	AES_ctx_set_iv
.def	AES_ctx_set_iv;	.scl	2;	.type	32;	.endef
AES_ctx_set_iv:
	push	ebp
	mov	ebp, esp
	push	esi
	push	edi

	mov	edi, [ebp+8]      # ctx
	add	edi, 176
	mov	esi, [ebp+12]     # iv
	mov	ecx, 16
	rep	movsb

	pop	edi
	pop	esi
	pop	ebp
	ret

# void AES_ECB_encrypt(AES_ctx* ctx, uint8_t* buf)
.globl	AES_ECB_encrypt
.def	AES_ECB_encrypt;	.scl	2;	.type	32;	.endef
AES_ECB_encrypt:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi

	mov	ebx, [ebp+8]      # ctx
	mov	esi, [ebp+12]     # buf

	push	esi
	push	ebx
	call	Cipher
	add	esp, 8

	pop	esi
	pop	ebx
	pop	ebp
	ret

# void AES_ECB_decrypt(AES_ctx* ctx, uint8_t* buf)
.globl	AES_ECB_decrypt
.def	AES_ECB_decrypt;	.scl	2;	.type	32;	.endef
AES_ECB_decrypt:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi

	mov	ebx, [ebp+8]      # ctx
	mov	esi, [ebp+12]     # buf

	push	esi
	push	ebx
	call	InvCipher
	add	esp, 8

	pop	esi
	pop	ebx
	pop	ebp
	ret

# void AES_CBC_encrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length)
.globl	AES_CBC_encrypt_buffer
.def	AES_CBC_encrypt_buffer;	.scl	2;	.type	32;	.endef
AES_CBC_encrypt_buffer:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	ebx, [ebp+8]      # ctx
	mov	esi, [ebp+12]     # buf
	mov	ecx, [ebp+16]     # length

	mov	edi, ebx
	add	edi, 176          # IV

	cmp	ecx, 16
	jb	.cbc_enc_done

.cbc_enc_loop:
	# XOR block with IV
	push	ecx
	push	esi
	push	edi
	mov	ecx, 16
.xor_loop:
	mov	al, [esi]
	xor	al, [edi]
	mov	[esi], al
	inc	esi
	inc	edi
	dec	ecx
	jnz	.xor_loop
	pop	edi
	pop	esi
	pop	ecx

	# Encrypt
	push	esi
	push	ebx
	call	Cipher
	add	esp, 8

	# Update IV = ciphertext
	mov	edi, ebx
	add	edi, 176
	mov	ecx, 16
	rep	movsb

	add	esi, 16
	sub	ecx, 16
	cmp	ecx, 16
	jae	.cbc_enc_loop

.cbc_enc_done:
	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# void AES_CBC_decrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length)
.globl	AES_CBC_decrypt_buffer
.def	AES_CBC_decrypt_buffer;	.scl	2;	.type	32;	.endef
AES_CBC_decrypt_buffer:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	ebx, [ebp+8]      # ctx
	mov	esi, [ebp+12]     # buf
	mov	ecx, [ebp+16]     # length

	mov	edi, ebx
	add	edi, 176          # IV

	cmp	ecx, 16
	jb	.cbc_dec_done

.cbc_dec_loop:
	# Save ciphertext for next IV
	push	ecx
	push	esi
	push	edi
	mov	ecx, 16
	push	esi
	rep	movsb
	pop	esi
	pop	edi
	pop	ecx

	# Decrypt
	push	esi
	push	ebx
	call	InvCipher
	add	esp, 8

	# XOR with previous IV
	push	ecx
	push	esi
	mov	ecx, 16
	mov	edi, ebx
	add	edi, 176
.xor_dec_loop:
	mov	al, [esi]
	xor	al, [edi]
	mov	[esi], al
	inc	esi
	inc	edi
	dec	ecx
	jnz	.xor_dec_loop
	pop	esi
	pop	ecx

	# Restore IV = saved ciphertext
	mov	edi, ebx
	add	edi, 176
	mov	esi, edi
	sub	esi, 16
	mov	ecx, 16
	rep	movsb

	add	esi, 16
	sub	ecx, 16
	cmp	ecx, 16
	jae	.cbc_dec_loop

.cbc_dec_done:
	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# void AES_CTR_xcrypt_buffer(AES_ctx* ctx, uint8_t* buf, size_t length)
.globl	AES_CTR_xcrypt_buffer
.def	AES_CTR_xcrypt_buffer;	.scl	2;	.type	32;	.endef
AES_CTR_xcrypt_buffer:
	push	ebp
	mov	ebp, esp
	push	ebx
	push	esi
	push	edi

	mov	ebx, [ebp+8]      # ctx
	mov	esi, [ebp+12]     # buf
	mov	ecx, [ebp+16]     # length

	mov	edi, ebx
	add	edi, 176          # IV (counter)
	mov	ebp, esp

.test_len:
	test	ecx, ecx
	jz	.ctr_done

	sub	esp, 16           # space for keystream block
	mov	eax, esp

.ctr_loop:
	test	ecx, ecx
	jz	.ctr_done

	# Generate keystream if needed
	mov	edx, [ebp-20]     # keystream_pos
	test	edx, edx
	jnz	.ctr_xor

	# Encrypt counter
	push	eax
	push	ebx
	call	Cipher
	add	esp, 8

	mov	dword [ebp-20], 16

.ctr_xor:
	mov	al, [eax+edx-16]
	xor	[esi], al
	inc	esi
	dec	ecx
	inc	edx
	mov	[ebp-20], edx
	cmp	edx, 16
	jl	.ctr_loop

	# Increment counter
	mov	edx, 15
.inc_loop:
	mov	al, [edi+edx]
	inc	al
	mov	[edi+edx], al
	cmp	al, 0
	jne	.ctr_loop
	dec	edx
	jns	.inc_loop
	jmp	.ctr_loop

.ctr_done:
	add	esp, 16
	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret

# ============================================================
# Data Section
# ============================================================
.section .rodata
.align 16

Rcon:
	.byte 0x8d, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40
	.byte 0x80, 0x1b, 0x36

.align 16
sbox:
	.byte 0x63,0x7C,0x77,0x7B,0xF2,0x6B,0x6F,0xC5,0x30,0x01,0x67,0x2B,0xFE,0xD7,0xAB,0x76
	.byte 0xCA,0x82,0xC9,0x7D,0xFA,0x59,0x47,0xF0,0xAD,0xD4,0xA2,0xAF,0x9C,0xA4,0x72,0xC0
	.byte 0xB7,0xFD,0x93,0x26,0x36,0x3F,0xF7,0xCC,0x34,0xA5,0xE5,0xF1,0x71,0xD8,0x31,0x15
	.byte 0x04,0xC7,0x23,0xC3,0x18,0x96,0x05,0x9A,0x07,0x12,0x80,0xE2,0xEB,0x27,0xB2,0x75
	.byte 0x09,0x83,0x2C,0x1A,0x1B,0x6E,0x5A,0xA0,0x52,0x3B,0xD6,0xB3,0x29,0xE3,0x2F,0x84
	.byte 0x53,0xD1,0x00,0xED,0x20,0xFC,0xB1,0x5B,0x6A,0xCB,0xBE,0x39,0x4A,0x4C,0x58,0xCF
	.byte 0xD0,0xEF,0xAA,0xFB,0x43,0x4D,0x33,0x85,0x45,0xF9,0x02,0x7F,0x50,0x3C,0x9F,0xA8
	.byte 0x51,0xA3,0x40,0x8F,0x92,0x9D,0x38,0xF5,0xBC,0xB6,0xDA,0x21,0x10,0xFF,0xF3,0xD2
	.byte 0xCD,0x0C,0x13,0xEC,0x5F,0x97,0x44,0x17,0xC4,0xA7,0x7E,0x3D,0x64,0x5D,0x19,0x73
	.byte 0x60,0x81,0x4F,0xDC,0x22,0x2A,0x90,0x88,0x46,0xEE,0xB8,0x14,0xDE,0x5E,0x0B,0xDB
	.byte 0xE0,0x32,0x3A,0x0A,0x49,0x06,0x24,0x5C,0xC2,0xD3,0xAC,0x62,0x91,0x95,0xE4,0x79
	.byte 0xE7,0xC8,0x37,0x6D,0x8D,0xD5,0x4E,0xA9,0x6C,0x56,0xF4,0xEA,0x65,0x7A,0xAE,0x08
	.byte 0xBA,0x78,0x25,0x2E,0x1C,0xA6,0xB4,0xC6,0xE8,0xDD,0x74,0x1F,0x4B,0xBD,0x8B,0x8A
	.byte 0x70,0x3E,0xB5,0x66,0x48,0x03,0xF6,0x0E,0x61,0x35,0x57,0xB9,0x86,0xC1,0x1D,0x9E
	.byte 0xE1,0xF8,0x98,0x11,0x69,0xD9,0x8E,0x94,0x9B,0x1E,0x87,0xE9,0xCE,0x55,0x28,0xDF
	.byte 0x8C,0xA1,0x89,0x0D,0xBF,0xE6,0x42,0x68,0x41,0x99,0x2D,0x0F,0xB0,0x54,0xBB,0x16

.align 16
rsbox:
	.byte 0x52,0x09,0x6A,0xD5,0x30,0x36,0xA5,0x38,0xBF,0x40,0xA3,0x9E,0x81,0xF3,0xD7,0xFB
	.byte 0x7C,0xE3,0x39,0x82,0x9B,0x2F,0xFF,0x87,0x34,0x8E,0x43,0x44,0xC4,0xDE,0xE9,0xCB
	.byte 0x54,0x7B,0x94,0x32,0xA6,0xC2,0x23,0x3D,0xEE,0x4C,0x95,0x0B,0x42,0xFA,0xC3,0x4E
	.byte 0x08,0x2E,0xA1,0x66,0x28,0xD9,0x24,0xB2,0x76,0x5B,0xA2,0x49,0x6D,0x8B,0xD1,0x25
	.byte 0x72,0xF8,0xF6,0x64,0x86,0x68,0x98,0x16,0xD4,0xA4,0x5C,0xCC,0x5D,0x65,0xB6,0x92
	.byte 0x6C,0x70,0x48,0x50,0xFD,0xED,0xB9,0xDA,0x5E,0x15,0x46,0x57,0xA7,0x8D,0x9D,0x84
	.byte 0x90,0xD8,0xAB,0x00,0x8C,0xBC,0xD3,0x0A,0xF7,0xE4,0x58,0x05,0xB8,0xB3,0x45,0x06
	.byte 0xD0,0x2C,0x1E,0x8F,0xCA,0x3F,0x0F,0x02,0xC1,0xAF,0xBD,0x03,0x01,0x13,0x8A,0x6B
	.byte 0x3A,0x91,0x11,0x41,0x4F,0x67,0xDC,0xEA,0x97,0xF2,0xCF,0xCE,0xF0,0xB4,0xE6,0x73
	.byte 0x96,0xAC,0x74,0x22,0xE7,0xAD,0x35,0x85,0xE2,0xF9,0x37,0xE8,0x1C,0x75,0xDF,0x6E
	.byte 0x47,0xF1,0x1A,0x71,0x1D,0x29,0xC5,0x89,0x6F,0xB7,0x62,0x0E,0xAA,0x18,0xBE,0x1B
	.byte 0xFC,0x56,0x3E,0x4B,0xC6,0xD2,0x79,0x20,0x9A,0xDB,0xC0,0xFE,0x78,0xCD,0x5A,0xF4
	.byte 0x1F,0xDD,0xA8,0x33,0x88,0x07,0xC7,0x31,0xB1,0x12,0x10,0x59,0x27,0x80,0xEC,0x5F
	.byte 0x60,0x51,0x7F,0xA9,0x19,0xB5,0x4A,0x0D,0x2D,0xE5,0x7A,0x9F,0x93,0xC9,0x9C,0xEF
	.byte 0xA0,0xE0,0x3B,0x4D,0xAE,0x2A,0xF5,0xB0,0xC8,0xEB,0xBB,0x3C,0x83,0x53,0x99,0x61
	.byte 0x17,0x2B,0x04,0x7E,0xBA,0x77,0xD6,0x26,0xE1,0x69,0x14,0x63,0x55,0x21,0x0C,0x7D

.ident "Libaes Build"