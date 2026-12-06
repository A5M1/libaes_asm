

        .arch armv8-a
        .text

        .global KeyExpansion
        .type   KeyExpansion, %function
KeyExpansion:

        ldp     x2, x3, [x1]
        stp     x2, x3, [x0]

        mov     w4, #4
        adrp    x5, sbox
        add     x5, x5, :lo12:sbox
        adrp    x6, Rcon
        add     x6, x6, :lo12:Rcon
        add     x7, x0, #16

.Lexpand_loop:

        ldrb    w8,  [x7, #-4]
        ldrb    w9,  [x7, #-3]
        ldrb    w10, [x7, #-2]
        ldrb    w11, [x7, #-1]

        tst     w4, #3
        b.ne    .Lno_schedule_core

        ldrb    w12, [x5, x9]
        ldrb    w13, [x5, x10]
        ldrb    w14, [x5, x11]
        ldrb    w15, [x5, x8]

        lsr     w16, w4, #2
        ldrb    w16, [x6, x16]
        eor     w12, w12, w16

        mov     w8,  w12
        mov     w9,  w13
        mov     w10, w14
        mov     w11, w15

.Lno_schedule_core:

        ldrb    w16, [x7, #-16]
        eor     w8, w8, w16
        ldrb    w16, [x7, #-15]
        eor     w9, w9, w16
        ldrb    w16, [x7, #-14]
        eor     w10, w10, w16
        ldrb    w16, [x7, #-13]
        eor     w11, w11, w16

        strb    w8,  [x7]
        strb    w9,  [x7, #1]
        strb    w10, [x7, #2]
        strb    w11, [x7, #3]

        add     w4, w4, #1
        add     x7, x7, #4
        cmp     w4, #44
        b.ne    .Lexpand_loop

        ret
        .size   KeyExpansion, .-KeyExpansion

        .global AddRoundKey
        .type   AddRoundKey, %function
AddRoundKey:
        uxtb    w2, w2
        lsl     w2, w2, #4
        add     x1, x1, w2, uxtw

        mov     w3, #0
.Lark_loop:
        ldrb    w4, [x1, x3]
        ldrb    w5, [x0, x3]
        eor     w4, w4, w5
        strb    w4, [x0, x3]
        add     w3, w3, #1
        cmp     w3, #16
        b.ne    .Lark_loop

        ret
        .size   AddRoundKey, .-AddRoundKey

        .global xtime
        .type   xtime, %function
xtime:

        lsr     w1, w0, #7
        and     w1, w1, #1
        mov     w2, #0x1b
        mul     w1, w1, w2
        lsl     w0, w0, #1
        eor     w0, w0, w1
        uxtb    w0, w0
        ret
        .size   xtime, .-xtime

        .global Cipher
        .type   Cipher, %function
Cipher:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x22, [sp, #-16]!
        stp     x23, x24, [sp, #-16]!
        stp     x25, x26, [sp, #-16]!
        stp     x27, x28, [sp, #-16]!

        mov     x19, x0
        mov     x20, x1
        adrp    x21, sbox
        add     x21, x21, :lo12:sbox

        mov     x0, x19
        mov     x1, x20
        mov     w2, #0
        bl      AddRoundKey

        mov     w22, #1

.Lcipher_round:

        mov     w3, #0
.Lsubbytes:
        ldrb    w4, [x19, x3]
        ldrb    w4, [x21, x4]
        strb    w4, [x19, x3]
        add     w3, w3, #1
        cmp     w3, #16
        b.ne    .Lsubbytes

        ldrb    w3,  [x19, #1]
        ldrb    w4,  [x19, #5]
        ldrb    w5,  [x19, #9]
        ldrb    w6,  [x19, #13]
        strb    w4,  [x19, #1]
        strb    w5,  [x19, #5]
        strb    w6,  [x19, #9]
        strb    w3,  [x19, #13]

        ldrb    w3,  [x19, #2]
        ldrb    w4,  [x19, #6]
        ldrb    w5,  [x19, #10]
        ldrb    w6,  [x19, #14]
        strb    w5,  [x19, #2]
        strb    w6,  [x19, #6]
        strb    w3,  [x19, #10]
        strb    w4,  [x19, #14]

        ldrb    w3,  [x19, #3]
        ldrb    w4,  [x19, #7]
        ldrb    w5,  [x19, #11]
        ldrb    w6,  [x19, #15]
        strb    w6,  [x19, #3]
        strb    w3,  [x19, #7]
        strb    w4,  [x19, #11]
        strb    w5,  [x19, #15]

        cmp     w22, #10
        b.eq    .Lcipher_final

        mov     w7, #0
.Lmix_columns:
        lsl     w8, w7, #2
        add     x9, x19, w8, uxtw
        ldrb    w10, [x9]
        ldrb    w11, [x9, #1]
        ldrb    w12, [x9, #2]
        ldrb    w13, [x9, #3]

        eor     w14, w10, w11
        eor     w14, w14, w12
        eor     w14, w14, w13

        eor     w15, w10, w11
        mov     w0, w15
        bl      xtime
        eor     w16, w10, w14
        eor     w16, w16, w0

        eor     w15, w11, w12
        mov     w0, w15
        bl      xtime
        eor     w17, w11, w14
        eor     w17, w17, w0

        eor     w15, w12, w13
        mov     w0, w15
        bl      xtime
        eor     w18, w12, w14
        eor     w18, w18, w0

        eor     w15, w13, w10
        mov     w0, w15
        bl      xtime
        eor     w15, w13, w14
        eor     w15, w15, w0

        stp     w16, w17, [x9]
        stp     w18, w15, [x9, #8]

        strb    w16, [x9]
        strb    w17, [x9, #1]
        strb    w18, [x9, #2]
        strb    w15, [x9, #3]

        add     w7, w7, #1
        cmp     w7, #4
        b.ne    .Lmix_columns

        mov     x0, x19
        mov     x1, x20
        mov     w2, w22
        bl      AddRoundKey

        add     w22, w22, #1
        b       .Lcipher_round

.Lcipher_final:

        mov     x0, x19
        mov     x1, x20
        mov     w2, #10
        bl      AddRoundKey

        ldp     x27, x28, [sp], #16
        ldp     x25, x26, [sp], #16
        ldp     x23, x24, [sp], #16
        ldp     x21, x22, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   Cipher, .-Cipher

        .global InvCipher
        .type   InvCipher, %function
InvCipher:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x22, [sp, #-16]!
        stp     x23, x24, [sp, #-16]!
        stp     x25, x26, [sp, #-16]!
        stp     x27, x28, [sp, #-16]!

        mov     x19, x0
        mov     x20, x1
        adrp    x21, rsbox
        add     x21, x21, :lo12:rsbox

        mov     x0, x19
        mov     x1, x20
        mov     w2, #10
        bl      AddRoundKey

        mov     w22, #9

.Linv_round:

        ldrb    w3,  [x19, #1]
        ldrb    w4,  [x19, #5]
        ldrb    w5,  [x19, #9]
        ldrb    w6,  [x19, #13]
        strb    w6,  [x19, #1]
        strb    w3,  [x19, #5]
        strb    w4,  [x19, #9]
        strb    w5,  [x19, #13]

        ldrb    w3,  [x19, #2]
        ldrb    w4,  [x19, #6]
        ldrb    w5,  [x19, #10]
        ldrb    w6,  [x19, #14]
        strb    w5,  [x19, #2]
        strb    w6,  [x19, #6]
        strb    w3,  [x19, #10]
        strb    w4,  [x19, #14]

        ldrb    w3,  [x19, #3]
        ldrb    w4,  [x19, #7]
        ldrb    w5,  [x19, #11]
        ldrb    w6,  [x19, #15]
        strb    w4,  [x19, #3]
        strb    w5,  [x19, #7]
        strb    w6,  [x19, #11]
        strb    w3,  [x19, #15]

        mov     w3, #0
.Linv_subbytes:
        ldrb    w4, [x19, x3]
        ldrb    w4, [x21, x4]
        strb    w4, [x19, x3]
        add     w3, w3, #1
        cmp     w3, #16
        b.ne   .Linv_subbytes

        mov     x0, x19
        mov     x1, x20
        mov     w2, w22
        bl      AddRoundKey

        cbz     w22, .Linv_final

        mov     w7, #0
.Linv_mix_columns:
        lsl     w8, w7, #2
        add     x9, x19, w8, uxtw
        ldrb    w10, [x9]
        ldrb    w11, [x9, #1]
        ldrb    w12, [x9, #2]
        ldrb    w13, [x9, #3]

        mov     w0, w10
        bl      xtime
        mov     w23, w0
        mov     w0, w23
        bl      xtime
        mov     w24, w0
        mov     w0, w24
        bl      xtime
        mov     w25, w0

        mov     w0, w11
        bl      xtime
        mov     w26, w0
        mov     w0, w26
        bl      xtime
        mov     w27, w0
        mov     w0, w27
        bl      xtime
        mov     w28, w0

        mov     w0, w12
        bl      xtime
        mov     w14, w0
        mov     w0, w14
        bl      xtime
        mov     w15, w0
        mov     w0, w15
        bl      xtime
        mov     w16, w0

        mov     w0, w13
        bl      xtime
        mov     w17, w0
        mov     w0, w17
        bl      xtime
        mov     w18, w0
        mov     w0, w18
        bl      xtime
        mov     w23, w0

        eor     w24, w24, w25
        eor     w24, w24, w0

        mov     w0, w10
        lsl     w1, w0, #1
        eor     w2, w1, w0
        lsl     w2, w2, #1
        eor     w2, w2, w0
        lsl     w2, w2, #1

        eor     w3, w25, w24
        eor     w3, w3, w23

        b       .Linv_mix_slow

.Linv_mix_slow:

        mov     w0, w10
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w3, w0
        eor     w3, w3, w2
        eor     w3, w3, w1

        mov     w0, w11
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w4, w0
        eor     w4, w4, w1
        eor     w4, w4, w11

        mov     w0, w12
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w5, w0
        eor     w5, w5, w2
        eor     w5, w5, w12

        mov     w0, w13
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w6, w0
        eor     w6, w6, w13

        eor     w3, w3, w4
        eor     w3, w3, w5
        eor     w3, w3, w6
        strb    w3, [x9]

        mov     w0, w10
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w3, w0
        eor     w3, w3, w10

        mov     w0, w11
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w4, w0
        eor     w4, w4, w2
        eor     w4, w4, w1

        mov     w0, w12
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w5, w0
        eor     w5, w5, w1
        eor     w5, w5, w12

        mov     w0, w13
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w6, w0
        eor     w6, w6, w2
        eor     w6, w6, w13

        eor     w3, w3, w4
        eor     w3, w3, w5
        eor     w3, w3, w6
        strb    w3, [x9, #1]

        mov     w0, w10
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w3, w0
        eor     w3, w3, w2
        eor     w3, w3, w10

        mov     w0, w11
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w4, w0
        eor     w4, w4, w11

        mov     w0, w12
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w5, w0
        eor     w5, w5, w2
        eor     w5, w5, w1

        mov     w0, w13
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w6, w0
        eor     w6, w6, w1
        eor     w6, w6, w13

        eor     w3, w3, w4
        eor     w3, w3, w5
        eor     w3, w3, w6
        strb    w3, [x9, #2]

        mov     w0, w10
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w3, w0
        eor     w3, w3, w1
        eor     w3, w3, w10

        mov     w0, w11
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w4, w0
        eor     w4, w4, w2
        eor     w4, w4, w11

        mov     w0, w12
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w5, w0
        eor     w5, w5, w12

        mov     w0, w13
        bl      xtime
        mov     w1, w0
        mov     w0, w1
        bl      xtime
        mov     w2, w0
        mov     w0, w2
        bl      xtime
        mov     w6, w0
        eor     w6, w6, w2
        eor     w6, w6, w1

        eor     w3, w3, w4
        eor     w3, w3, w5
        eor     w3, w3, w6
        strb    w3, [x9, #3]

        add     w7, w7, #1
        cmp     w7, #4
        b.ne    .Linv_mix_columns

        sub     w22, w22, #1
        b       .Linv_round

.Linv_final:
        ldp     x27, x28, [sp], #16
        ldp     x25, x26, [sp], #16
        ldp     x23, x24, [sp], #16
        ldp     x21, x22, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   InvCipher, .-InvCipher

        .global AES_init_ctx
        .type   AES_init_ctx, %function
AES_init_ctx:
        b       KeyExpansion
        .size   AES_init_ctx, .-AES_init_ctx

        .global AES_init_ctx_iv
        .type   AES_init_ctx_iv, %function
AES_init_ctx_iv:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x30, [sp, #-16]!
        mov     x19, x0
        mov     x21, x2
        bl      KeyExpansion
        ldp     x2, x3, [x21]
        stp     x2, x3, [x19, #176]
        ldp     x21, x30, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   AES_init_ctx_iv, .-AES_init_ctx_iv

        .global AES_ctx_set_iv
        .type   AES_ctx_set_iv, %function
AES_ctx_set_iv:
        ldp     x2, x3, [x1]
        stp     x2, x3, [x0, #176]
        ret
        .size   AES_ctx_set_iv, .-AES_ctx_set_iv

        .global AES_ECB_encrypt
        .type   AES_ECB_encrypt, %function
AES_ECB_encrypt:
        mov     x2, x0
        mov     x0, x1
        mov     x2, x0
        mov     x0, x1
        mov     x1, x2
        b       Cipher
        .size   AES_ECB_encrypt, .-AES_ECB_encrypt

        .global AES_ECB_decrypt
        .type   AES_ECB_decrypt, %function
AES_ECB_decrypt:
        mov     x2, x0
        mov     x0, x1
        mov     x1, x2
        b       InvCipher
        .size   AES_ECB_decrypt, .-AES_ECB_decrypt

        .global AES_CBC_encrypt_buffer
        .type   AES_CBC_encrypt_buffer, %function
AES_CBC_encrypt_buffer:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x22, [sp, #-16]!
        stp     x23, x30, [sp, #-16]!

        mov     x19, x0
        mov     x20, x1
        mov     w21, w2
        mov     w22, #0

.Lcbc_enc_loop:
        cmp     w22, w21
        b.hs    .Lcbc_enc_done

        add     x9, x20, w22, uxtw
        add     x10, x19, #176
        mov     w11, #0
.Lcbc_enc_xor:
        ldrb    w12, [x9, x11]
        ldrb    w13, [x10, x11]
        eor     w12, w12, w13
        strb    w12, [x9, x11]
        add     w11, w11, #1
        cmp     w11, #16
        b.ne    .Lcbc_enc_xor

        mov     x0, x9
        mov     x1, x19
        bl      Cipher

        add     x9, x20, w22, uxtw
        ldp     x2, x3, [x9]
        stp     x2, x3, [x19, #176]

        add     w22, w22, #16
        b       .Lcbc_enc_loop

.Lcbc_enc_done:
        ldp     x23, x30, [sp], #16
        ldp     x21, x22, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   AES_CBC_encrypt_buffer, .-AES_CBC_encrypt_buffer

        .global AES_CBC_decrypt_buffer
        .type   AES_CBC_decrypt_buffer, %function
AES_CBC_decrypt_buffer:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x22, [sp, #-16]!
        stp     x23, x24, [sp, #-16]!
        stp     x25, x30, [sp, #-16]!

        mov     x19, x0
        mov     x20, x1
        mov     w21, w2
        mov     w22, #0

.Lcbc_dec_loop:
        cmp     w22, w21
        b.hs    .Lcbc_dec_done

        add     x23, x20, w22, uxtw

        ldp     x24, x25, [x23]

        mov     x0, x23
        mov     x1, x19
        bl      InvCipher

        add     x9, x19, #176
        mov     w11, #0
.Lcbc_dec_xor:
        ldrb    w12, [x23, x11]
        ldrb    w13, [x9, x11]
        eor     w12, w12, w13
        strb    w12, [x23, x11]
        add     w11, w11, #1
        cmp     w11, #16
        b.ne    .Lcbc_dec_xor

        stp     x24, x25, [x19, #176]

        add     w22, w22, #16
        b       .Lcbc_dec_loop

.Lcbc_dec_done:
        ldp     x25, x30, [sp], #16
        ldp     x23, x24, [sp], #16
        ldp     x21, x22, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   AES_CBC_decrypt_buffer, .-AES_CBC_decrypt_buffer

        .global AES_CTR_xcrypt_buffer
        .type   AES_CTR_xcrypt_buffer, %function
AES_CTR_xcrypt_buffer:
        stp     x19, x20, [sp, #-16]!
        stp     x21, x22, [sp, #-16]!
        stp     x23, x24, [sp, #-16]!
        stp     x25, x26, [sp, #-16]!
        stp     x27, x30, [sp, #-16]!

        sub     sp, sp, #32

        mov     x19, x0
        mov     x20, x1
        mov     w21, w2
        mov     w22, #16

.Lctr_loop:
        cbz     w21, .Lctr_done

        cmp     w22, #16
        b.ne    .Lctr_xor

        add     x0, x19, #176
        mov     x1, x19
        mov     x2, sp
        bl      Cipher

        ldp     x2, x3, [x19, #176]
        stp     x2, x3, [sp]
        mov     x0, sp
        mov     x1, x19
        bl      Cipher

        mov     w3, #15
.Lctr_inc_loop:
        ldrb    w4, [x19, x3, uxtw]
        add     x4, x19, w3, uxtw
        ldrb    w4, [x4, #176]
        cmp     w4, #0xff
        b.ne    .Lctr_inc_byte
        add     x4, x19, w3, uxtw
        strb    wzr, [x4, #176]
        subs    w3, w3, #1
        b.hs    .Lctr_inc_loop
        b       .Lctr_inc_done
.Lctr_inc_byte:
        add     w4, w4, #1
        add     x5, x19, w3, uxtw
        strb    w4, [x5, #176]
.Lctr_inc_done:
        mov     w22, #0

.Lctr_xor:
        ldrb    w4, [sp, x22]
        ldrb    w5, [x20]
        eor     w4, w4, w5
        strb    w4, [x20]
        add     w22, w22, #1
        add     x20, x20, #1
        subs    w21, w21, #1
        b.ne    .Lctr_loop

.Lctr_done:
        add     sp, sp, #32
        ldp     x27, x30, [sp], #16
        ldp     x25, x26, [sp], #16
        ldp     x23, x24, [sp], #16
        ldp     x21, x22, [sp], #16
        ldp     x19, x20, [sp], #16
        ret
        .size   AES_CTR_xcrypt_buffer, .-AES_CTR_xcrypt_buffer

        .section .rodata
        .align  4

Rcon:
        .byte   0x8d, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36
        .align  4

rsbox:
        .byte   0x52,0x09,0x6A,0xD5,0x30,0x36,0xA5,0x38,0xBF,0x40,0xA3,0x9E,0x81,0xF3,0xD7,0xFB
        .byte   0x7C,0xE3,0x39,0x82,0x9B,0x2F,0xFF,0x87,0x34,0x8E,0x43,0x44,0xC4,0xDE,0xE9,0xCB
        .byte   0x54,0x7B,0x94,0x32,0xA6,0xC2,0x23,0x3D,0xEE,0x4C,0x95,0x0B,0x42,0xFA,0xC3,0x4E
        .byte   0x08,0x2E,0xA1,0x66,0x28,0xD9,0x24,0xB2,0x76,0x5B,0xA2,0x49,0x6D,0x8B,0xD1,0x25
        .byte   0x72,0xF8,0xF6,0x64,0x86,0x68,0x98,0x16,0xD4,0xA4,0x5C,0xCC,0x5D,0x65,0xB6,0x92
        .byte   0x6C,0x70,0x48,0x50,0xFD,0xED,0xB9,0xDA,0x5E,0x15,0x46,0x57,0xA7,0x8D,0x9D,0x84
        .byte   0x90,0xD8,0xAB,0x00,0x8C,0xBC,0xD3,0x0A,0xF7,0xE4,0x58,0x05,0xB8,0xB3,0x45,0x06
        .byte   0xD0,0x2C,0x1E,0x8F,0xCA,0x3F,0x0F,0x02,0xC1,0xAF,0xBD,0x03,0x01,0x13,0x8A,0x6B
        .byte   0x3A,0x91,0x11,0x41,0x4F,0x67,0xDC,0xEA,0x97,0xF2,0xCF,0xCE,0xF0,0xB4,0xE6,0x73
        .byte   0x96,0xAC,0x74,0x22,0xE7,0xAD,0x35,0x85,0xE2,0xF9,0x37,0xE8,0x1C,0x75,0xDF,0x6E
        .byte   0x47,0xF1,0x1A,0x71,0x1D,0x29,0xC5,0x89,0x6F,0xB7,0x62,0x0E,0xAA,0x18,0xBE,0x1B
        .byte   0xFC,0x56,0x3E,0x4B,0xC6,0xD2,0x79,0x20,0x9A,0xDB,0xC0,0xFE,0x78,0xCD,0x5A,0xF4
        .byte   0x1F,0xDD,0xA8,0x33,0x88,0x07,0xC7,0x31,0xB1,0x12,0x10,0x59,0x27,0x80,0xEC,0x5F
        .byte   0x60,0x51,0x7F,0xA9,0x19,0xB5,0x4A,0x0D,0x2D,0xE5,0x7A,0x9F,0x93,0xC9,0x9C,0xEF
        .byte   0xA0,0xE0,0x3B,0x4D,0xAE,0x2A,0xF5,0xB0,0xC8,0xEB,0xBB,0x3C,0x83,0x53,0x99,0x61
        .byte   0x17,0x2B,0x04,0x7E,0xBA,0x77,0xD6,0x26,0xE1,0x69,0x14,0x63,0x55,0x21,0x0C,0x7D
        .align  4

sbox:
        .byte   0x63,0x7C,0x77,0x7B,0xF2,0x6B,0x6F,0xC5,0x30,0x01,0x67,0x2B,0xFE,0xD7,0xAB,0x76
        .byte   0xCA,0x82,0xC9,0x7D,0xFA,0x59,0x47,0xF0,0xAD,0xD4,0xA2,0xAF,0x9C,0xA4,0x72,0xC0
        .byte   0xB7,0xFD,0x93,0x26,0x36,0x3F,0xF7,0xCC,0x34,0xA5,0xE5,0xF1,0x71,0xD8,0x31,0x15
        .byte   0x04,0xC7,0x23,0xC3,0x18,0x96,0x05,0x9A,0x07,0x12,0x80,0xE2,0xEB,0x27,0xB2,0x75
        .byte   0x09,0x83,0x2C,0x1A,0x1B,0x6E,0x5A,0xA0,0x52,0x3B,0xD6,0xB3,0x29,0xE3,0x2F,0x84
        .byte   0x53,0xD1,0x00,0xED,0x20,0xFC,0xB1,0x5B,0x6A,0xCB,0xBE,0x39,0x4A,0x4C,0x58,0xCF
        .byte   0xD0,0xEF,0xAA,0xFB,0x43,0x4D,0x33,0x85,0x45,0xF9,0x02,0x7F,0x50,0x3C,0x9F,0xA8
        .byte   0x51,0xA3,0x40,0x8F,0x92,0x9D,0x38,0xF5,0xBC,0xB6,0xDA,0x21,0x10,0xFF,0xF3,0xD2
        .byte   0xCD,0x0C,0x13,0xEC,0x5F,0x97,0x44,0x17,0xC4,0xA7,0x7E,0x3D,0x64,0x5D,0x19,0x73
        .byte   0x60,0x81,0x4F,0xDC,0x22,0x2A,0x90,0x88,0x46,0xEE,0xB8,0x14,0xDE,0x5E,0x0B,0xDB
        .byte   0xE0,0x32,0x3A,0x0A,0x49,0x06,0x24,0x5C,0xC2,0xD3,0xAC,0x62,0x91,0x95,0xE4,0x79
        .byte   0xE7,0xC8,0x37,0x6D,0x8D,0xD5,0x4E,0xA9,0x6C,0x56,0xF4,0xEA,0x65,0x7A,0xAE,0x08
        .byte   0xBA,0x78,0x25,0x2E,0x1C,0xA6,0xB4,0xC6,0xE8,0xDD,0x74,0x1F,0x4B,0xBD,0x8B,0x8A
        .byte   0x70,0x3E,0xB5,0x66,0x48,0x03,0xF6,0x0E,0x61,0x35,0x57,0xB9,0x86,0xC1,0x1D,0x9E
        .byte   0xE1,0xF8,0x98,0x11,0x69,0xD9,0x8E,0x94,0x9B,0x1E,0x87,0xE9,0xCE,0x55,0x28,0xDF
        .byte   0x8C,0xA1,0x89,0x0D,0xBF,0xE6,0x42,0x68,0x41,0x99,0x2D,0x0F,0xB0,0x54,0xBB,0x16
        .align  4