; Intel 80C196KB, MS40.1 5112. Hex operands, destination first, file offsets.

; R1A = 0x8000, R1B = 0x80
2344  a1 00 80 1a          LD     R1A, #8000

; Resolve active index. ORI and MOD both select FC90.
24DA  ef 34 33             LCALL  5811
24DD  d3 22                JNC    2501

; Copy four base pointers, then flatten ten directories into RAM at 05D8
2501  a1 d0 05 6c          LD     R6C, #05D0
2505  a2 69 6a             LD     R6A, [R68]+
2508  c2 6d 6a             ST     [R6C]+, R6A
250B  a2 69 6a             LD     R6A, [R68]+
250E  a0 6a 86             LD     R86, R6A
2511  c2 6d 6a             ST     [R6C]+, R6A
2514  a2 69 6a             LD     R6A, [R68]+
2517  a0 6a 84             LD     R84, R6A
251A  c2 6d 6a             ST     [R6C]+, R6A
251D  a2 69 6a             LD     R6A, [R68]+
2520  a0 6a 88             LD     R88, R6A
2523  c2 6d 6a             ST     [R6C]+, R6A
; Each directory starts with count followed by absolute table pointers
2526  b1 0a 6e             LDB    R6E, #0A
2529  a2 69 6a             LD     R6A, [R68]+
252C  a2 6b 70             LD     R70, [R6A]+
252F  a2 6b 72             LD     R72, [R6A]+
2532  c2 6d 72             ST     [R6C]+, R72
2535  e0 70 f7             DJNZ   R70, 252F
2538  e0 6e ee             DJNZ   R6E, 2529

256C  a3 01 48 07 68       LD     R68, [0748]
2571  a2 69 70             LD     R70, [R68]+
2574  c3 01 8c 07 70       ST     [078C], R70
2579  a2 69 72             LD     R72, [R68]+
257C  c3 01 8e 07 72       ST     [078E], R72

28F9  b3 01 04 0d 76       LDB    R76, [0D04]
28FE  b3 01 25 07 75       LDB    R75, [0725]
2903  b3 01 24 07 74       LDB    R74, [0724]
2908  b3 01 32 0d 70       LDB    R70, [0D32]
290D  88 00 74             CMP    R74, R00
2910  d7 05                JNE    2917
2912  98 00 70             CMPB   R70, R00
2915  df 46                JE     295D

3006  11 6e                CLRB   R6E
3008  b3 01 64 0c 6a       LDB    R6A, [0C64]
300D  b3 01 eb 01 68       LDB    R68, [01EB]
3012  36 10 f8             JBC    R10.6, 300D
3015  38 68 24             JBS    R68.0, 303C
3018  b3 01 d5 02 74       LDB    R74, [02D5]
301D  9b 85 4c 00 74       CMPB   R74, [R84+4C]
3022  d9 0e                JH     3032
3024  36 b9 02             JBC    RB9.6, 3029
3027  20 76                SJMP   309F
3029  9b 85 4d 00 74       CMPB   R74, [R84+4D]
302E  d3 07                JNC    3037
3030  20 0d                SJMP   303F
3032  b1 01 6e             LDB    R6E, #01
3035  20 08                SJMP   303F
3037  b1 02 6e             LDB    R6E, #02
303A  20 03                SJMP   303F
303C  b1 04 6e             LDB    R6E, #04
303F  b3 01 fe 06 6c       LDB    R6C, [06FE]
3044  98 00 6e             CMPB   R6E, R00
3047  d7 13                JNE    305C
3049  98 00 6c             CMPB   R6C, R00
304C  df 03                JE     3051
304E  e0 6c 3e             DJNZ   R6C, 308F
3051  36 6a 3b             JBC    R6A.6, 308F
3054  71 bf 6a             ANDB   R6A, #BF
3057  91 80 6a             ORB    R6A, #80
305A  20 2e                SJMP   308A
305C  36 6a 07             JBC    R6A.6, 3066
305F  9b 85 48 00 6c       CMPB   R6C, [R84+48]
3064  db 2e                JC     3094
3066  b3 01 9d 00 68       LDB    R68, [009D]
306B  b3 01 15 05 69       LDB    R69, [0515]
3070  b3 85 47 00 70       LDB    R70, [R84+47]
3075  b3 85 48 00 71       LDB    R71, [R84+48]
307A  b1 44 6b             LDB    R6B, #44
307D  b1 00 6d             LDB    R6D, #00
3080  b1 06 6f             LDB    R6F, #06
3083  a1 63 0c 72          LD     R72, #0C63
3087  ef bf 25             LCALL  5649
308A  c7 01 64 0c 6a       STB    [0C64], R6A
308F  c7 01 fe 06 6c       STB    [06FE], R6C

47C4  c6 6b 9a             STB    [R6A]+, R9A
47C7  c6 6b 9b             STB    [R6A]+, R9B
47CA  b3 01 3e 02 68       LDB    R68, [023E]
47CF  c6 6b 68             STB    [R6A]+, R68
47D2  b3 01 3d 02 68       LDB    R68, [023D]
47D7  c6 6b 68             STB    [R6A]+, R68
47DA  b3 01 47 02 68       LDB    R68, [0247]
47DF  c6 6b 68             STB    [R6A]+, R68
47E2  a3 01 96 02 68       LD     R68, [0296]
47E7  c6 6b 68             STB    [R6A]+, R68
47EA  c6 6b 69             STB    [R6A]+, R69

4D9F  b3 01 4c 07 77       LDB    R77, [074C]
4DA4  38 77 3a             JBS    R77.0, 4DE1
4DA7  b0 00 71             LDB    R71, R00
4DAA  ef 64 0a             LCALL  5811
4DAD  db 63                JC     4E12
4DAF  a3 01 48 07 6c       LD     R6C, [0748]
4DB4  65 03 00 6c          ADD    R6C, #0003
4DB8  b2 6c 6a             LDB    R6A, [R6C]
4DBB  34 6a 54             JBC    R6A.4, 4E12
4DBE  c3 01 94 07 68       ST     [0794], R68
4DC3  c7 01 32 0d 00       STB    [0D32], R00
4DC8  b3 01 32 0d 76       LDB    R76, [0D32]
4DCD  ef 17 0a             LCALL  57E7
4DD0  c7 01 4c 07 77       STB    [074C], R77
4DD5  c7 01 32 0d 76       STB    [0D32], R76
4DDA  c7 01 98 07 71       STB    [0798], R71
4DDF  20 22                SJMP   4E03
4DE1  b3 01 98 07 71       LDB    R71, [0798]
4DE6  a3 01 94 07 72       LD     R72, [0794]
4DEB  a3 01 46 07 68       LD     R68, [0746]
4DF0  65 1f 00 68          ADD    R68, #001F
4DF4  88 68 72             CMP    R72, R68
4DF7  df 19                JE     4E12
4DF9  a2 73 68             LD     R68, [R72]+
4DFC  c3 01 94 07 72       ST     [0794], R72
4E01  27 c5                SJMP   4DC8
4E03  71 fc 4a             ANDB   R4A, #FC
4E06  91 04 4a             ORB    R4A, #04
4E09  ad 02 70             LDBZE  R70, #02
4E0C  c3 01 20 05 70       ST     [0520], R70
4E11  f0                   RET

; Y bracket: R80 row, R7C / R7E fraction, R82 bit 1 clamps
5380  a2 6e 6e             LD     R6E, [R6E]
5383  ae 6f 6c             LDBZE  R6C, [R6E]+
5386  64 6c 6e             ADD    R6E, R6C
5389  b0 6c 80             LDB    R80, R6C
538C  ac 68 7c             LDBZE  R7C, R68
538F  11 82                CLRB   R82
5391  05 6e                DEC    R6E
5393  9a 6e 7c             CMPB   R7C, [R6E]
5396  db 07                JC     539F
5398  e0 80 f6             DJNZ   R80, 5391
539B  b1 02 82             LDB    R82, #02
539E  f0                   RET
539F  98 80 6c             CMPB   R6C, R80
53A2  d7 06                JNE    53AA
53A4  b1 02 82             LDB    R82, #02
53A7  15 80                DECB   R80
53A9  f0                   RET
53AA  b2 6f 6d             LDB    R6D, [R6E]+
53AD  78 6d 7c             SUBB   R7C, R6D
53B0  ae 6e 7e             LDBZE  R7E, [R6E]
53B3  78 6d 7e             SUBB   R7E, R6D
53B6  15 80                DECB   R80
53B8  f0                   RET
; X bracket: R81 column, R78 / R7A fraction, R83 width, R82 bit 0 clamps
53B9  a2 6e 6e             LD     R6E, [R6E]
53BC  ae 6f 6c             LDBZE  R6C, [R6E]+
53BF  b0 6c 83             LDB    R83, R6C
53C2  64 6c 6e             ADD    R6E, R6C
53C5  b0 83 81             LDB    R81, R83
53C8  ac 68 78             LDBZE  R78, R68
53CB  05 6e                DEC    R6E
53CD  9a 6e 78             CMPB   R78, [R6E]
53D0  db 07                JC     53D9
53D2  e0 81 f6             DJNZ   R81, 53CB
53D5  91 01 82             ORB    R82, #01
53D8  f0                   RET
53D9  98 81 83             CMPB   R83, R81
53DC  d7 06                JNE    53E4
53DE  91 01 82             ORB    R82, #01
53E1  15 81                DECB   R81
53E3  f0                   RET
53E4  b2 6f 6d             LDB    R6D, [R6E]+
53E7  78 6d 78             SUBB   R78, R6D
53EA  ae 6e 7a             LDBZE  R7A, [R6E]
53ED  78 6d 7a             SUBB   R7A, R6D
53F0  15 81                DECB   R81
53F2  f0                   RET

5473  a2 6e 6e             LD     R6E, [R6E]
5476  ae 6f 6c             LDBZE  R6C, [R6E]+
5479  64 6c 6e             ADD    R6E, R6C
547C  b0 6c 80             LDB    R80, R6C
547F  05 6e                DEC    R6E
5481  9a 6e 68             CMPB   R68, [R6E]
5484  db 04                JC     548A
5486  e0 80 f6             DJNZ   R80, 547F
5489  f0                   RET
548A  15 80                DECB   R80
548C  f0                   RET

; Y interpolation. Truncate magnitude before applying sign.
54EE  68 6c 70             SUB    R70, R6C
54F1  db 0d                JC     5500
54F3  03 70                NEG    R70
54F5  6c 7c 70             MULU   R70, R7C
54F8  8c 7e 70             DIVU   R70, R7E
54FB  48 70 6c 6c          SUB    R6C, R6C, R70
54FF  f0                   RET
5500  6c 7c 70             MULU   R70, R7C
5503  8c 7e 70             DIVU   R70, R7E
5506  64 70 6c             ADD    R6C, R70
5509  f0                   RET
; X interpolation
550A  68 6c 70             SUB    R70, R6C
550D  db 0d                JC     551C
550F  03 70                NEG    R70
5511  6c 78 70             MULU   R70, R78
5514  8c 7a 70             DIVU   R70, R7A
5517  48 70 6c 6c          SUB    R6C, R6C, R70
551B  f0                   RET
551C  6c 78 70             MULU   R70, R78
551F  8c 7a 70             DIVU   R70, R7A
5522  64 70 6c             ADD    R6C, R70
5525  f0                   RET
5526  ac 80 6a             LDBZE  R6A, R80
5529  64 6e 6a             ADD    R6A, R6E
552C  ae 6a 6c             LDBZE  R6C, [R6A]
552F  31 82 01             JBC    R82.1, 5533
5532  f0                   RET
5533  af 6a 01 70          LDBZE  R70, [R6A+01]
5537  2f b5                SCALL  54EE
5539  f0                   RET

; Byte lookup: R6E + R80 * R83 + R81, interpolate X then Y
5551  5c 80 83 6a          MULUB  R6A, R83, R80
5555  ac 81 68             LDBZE  R68, R81
5558  64 68 6a             ADD    R6A, R68
555B  64 6e 6a             ADD    R6A, R6E
555E  ae 6a 6c             LDBZE  R6C, [R6A]
5561  38 82 06             JBS    R82.0, 556A
5564  af 6a 01 70          LDBZE  R70, [R6A+01]
5568  2f a0                SCALL  550A
556A  39 82 1d             JBS    R82.1, 558A
556D  a0 6c 68             LD     R68, R6C
5570  ac 83 70             LDBZE  R70, R83
5573  64 70 6a             ADD    R6A, R70
5576  ae 6a 6c             LDBZE  R6C, [R6A]
5579  38 82 06             JBS    R82.0, 5582
557C  af 6a 01 70          LDBZE  R70, [R6A+01]
5580  2f 88                SCALL  550A
5582  a0 6c 70             LD     R70, R6C
5585  a0 68 6c             LD     R6C, R68
5588  2f 64                SCALL  54EE
558A  f0                   RET
; Same brackets reused for little-endian word lookup
558B  5c 80 83 6a          MULUB  R6A, R83, R80
558F  ac 81 68             LDBZE  R68, R81
5592  64 68 6a             ADD    R6A, R68
5595  09 01 6a             SHL    R6A, #01
5598  64 6e 6a             ADD    R6A, R6E
559B  a2 6a 6c             LD     R6C, [R6A]
559E  38 82 06             JBS    R82.0, 55A7
55A1  a3 6a 02 70          LD     R70, [R6A+02]
55A5  2f 63                SCALL  550A
55A7  39 82 20             JBS    R82.1, 55CA
55AA  a0 6c 68             LD     R68, R6C
55AD  ac 83 70             LDBZE  R70, R83
55B0  09 01 70             SHL    R70, #01
55B3  64 70 6a             ADD    R6A, R70
55B6  a2 6a 6c             LD     R6C, [R6A]
55B9  38 82 06             JBS    R82.0, 55C2
55BC  a3 6a 02 70          LD     R70, [R6A+02]
55C0  2f 48                SCALL  550A
55C2  a0 6c 70             LD     R70, R6C
55C5  a0 68 6c             LD     R6C, R68
55C8  2f 24                SCALL  54EE
55CA  f0                   RET
55CB  ac 80 6a             LDBZE  R6A, R80
55CE  64 6e 6a             ADD    R6A, R6E
55D1  ae 6a 6c             LDBZE  R6C, [R6A]
55D4  f0                   RET

; R6C = sum of bytes [R68, R6A) modulo 65536
5789  01 6c                CLR    R6C
578B  ae 69 6e             LDBZE  R6E, [R68]+
578E  64 6e 6c             ADD    R6C, R6E
5791  88 68 6a             CMP    R6A, R68
5794  d7 f5                JNE    578B
5796  f0                   RET
; Program check, 1C00 through C527
5797  c4 76 00             STB    R76, R00
579A  a1 00 1c 68          LD     R68, #1C00
579E  a1 28 c5 6a          LD     R6A, #C528
57A2  2f e5                SCALL  5789
57A4  8b 01 28 c5 6c       CMP    R6C, [C528]
57A9  df 03                JE     57AE
57AB  91 01 76             ORB    R76, #01
57AE  3c c3 2d             JBS    RC3.4, 57DE
; Bit 4 of 078F (copied from CDA7) gates section checks
57B1  b3 01 8f 07 68       LDB    R68, [078F]
57B6  34 68 25             JBC    R68.4, 57DE
; 15 checks: index first, then 14 section pointers
57B9  b1 0f 70             LDB    R70, #0F
57BC  a3 01 46 07 74       LD     R74, [0746]
57C1  65 03 00 74          ADD    R74, #0003
57C5  a0 74 68             LD     R68, R74
57C8  b0 00 77             LDB    R77, R00
57CB  b0 00 71             LDB    R71, R00
57CE  28 17                SCALL  57E7
57D0  a2 75 68             LD     R68, [R74]+
57D3  e0 70 f8             DJNZ   R70, 57CE
57D6  71 fe 77             ANDB   R77, #FE
57D9  c7 01 4c 07 77       STB    [074C], R77
57DE  c7 01 32 0d 76       STB    [0D32], R76
57E3  ef 13 d1             LCALL  28F9
57E6  f0                   RET
; Input points two bytes past section start. First word gives checksum address.
57E7  69 02 00 68          SUB    R68, #0002
57EB  a2 68 6a             LD     R6A, [R68]
57EE  2f 99                SCALL  5789
57F0  8a 6a 6c             CMP    R6C, [R6A]
57F3  df 13                JE     5808
57F5  38 77 08             JBS    R77.0, 5800
57F8  91 04 76             ORB    R76, #04
57FB  91 08 71             ORB    R71, #08
57FE  20 08                SJMP   5808
; Subsequent section mismatch sets R76 bit 1
5800  91 02 76             ORB    R76, #02
5803  91 02 71             ORB    R71, #02
5806  20 00                SJMP   5808
5808  91 01 77             ORB    R77, #01
580B  c7 01 4c 07 77       STB    [074C], R77
5810  f0                   RET
; Locate active master directory
5811  b3 01 25 07 76       LDB    R76, [0725]
5816  a1 ff ff 6c          LD     R6C, #FFFF
581A  a1 90 fc 68          LD     R68, #FC90
581E  8a 68 6c             CMP    R6C, [R68]
5821  df 3e                JE     5861
5823  45 1c 00 68 6a       ADD    R6A, R68, #001C
5828  8a 6a 68             CMP    R68, [R6A]
582B  d1 51                JNH    587E
582D  49 22 00 68 6a       SUB    R6A, R68, #0022
5832  8a 6a 6c             CMP    R6C, [R6A]
5835  df 05                JE     583C
5837  a0 6a 68             LD     R68, R6A
583A  27 e7                SJMP   5823
583C  45 1c 00 68 6c       ADD    R6C, R68, #001C
5841  a2 6c 6e             LD     R6E, [R6C]
5844  c3 01 f6 06 6e       ST     [06F6], R6E
5849  a2 68 6c             LD     R6C, [R68]
584C  65 02 00 6c          ADD    R6C, #0002
5850  c3 01 48 07 6c       ST     [0748], R6C
5855  49 03 00 68 6c       SUB    R6C, R68, #0003
585A  c3 01 46 07 6c       ST     [0746], R6C
585F  f8                   CLRC
5860  f0                   RET
5861  a1 ff ff 68          LD     R68, #FFFF
5865  c3 01 48 07 68       ST     [0748], R68
586A  a1 a0 cd 68          LD     R68, #CDA0
586E  c3 01 f6 06 68       ST     [06F6], R68
5873  a1 af fc 68          LD     R68, #FCAF
5877  c3 01 46 07 68       ST     [0746], R68
587C  f9                   SETC
587D  f0                   RET
587E  91 80 76             ORB    R76, #80
5881  c7 01 25 07 76       STB    [0725], R76
5886  27 b4                SJMP   583C

; Read period and cylinder index from shared memory
5A5A  91 10 b6             ORB    RB6, #10
5A5D  b3 01 27 01 68       LDB    R68, [0127]
5A62  36 10 f8             JBC    R10.6, 5A5D
5A65  71 01 68             ANDB   R68, #01
5A68  11 69                CLRB   R69
5A6A  64 68 68             ADD    R68, R68
5A6D  b3 69 28 01 6a       LDB    R6A, [R68+128]
5A72  36 10 f8             JBC    R10.6, 5A6D
5A75  07 68                INC    R68
5A77  b3 69 28 01 6b       LDB    R6B, [R68+128]
5A7C  36 10 f8             JBC    R10.6, 5A77
5A7F  c0 6c 6a             ST     R6C, R6A
5A82  88 00 6c             CMP    R6C, R00
5A85  d7 03                JNE    5A8A
5A87  e7 49 04             LJMP   5ED3
5A8A  b0 99 98             LDB    R98, R99
5A8D  b3 01 a6 01 68       LDB    R68, [01A6]
5A92  36 10 f8             JBC    R10.6, 5A8D
5A95  99 06 68             CMPB   R68, #06
5A98  d3 13                JNC    5AAD
5A9A  91 20 b6             ORB    RB6, #20
5A9D  b1 07 cc             LDB    RCC, #07
5AA0  55 01 98 68          ADDB   R68, R98, #01
5AA4  99 06 68             CMPB   R68, #06
5AA7  d7 07                JNE    5AB0
5AA9  11 68                CLRB   R68
5AAB  20 03                SJMP   5AB0
5AAD  71 df b6             ANDB   RB6, #DF
5AB0  b0 68 99             LDB    R99, R68
; 1,000,000 / period, limited to 8191
5AB3  a1 40 42 68          LD     R68, #4240
5AB7  a1 0f 00 6a          LD     R6A, #000F
5ABB  8c 6c 68             DIVU   R68, R6C
5ABE  89 ff 1f 68          CMP    R68, #1FFF
5AC2  d1 04                JNH    5AC8
5AC4  a1 ff 1f 68          LD     R68, #1FFF
5AC8  c0 9a 68             ST     R9A, R68
5ACB  09 03 68             SHL    R68, #03
; R9D = floor(RPM / 32)
5ACE  c4 9d 69             STB    R9D, R69
5AD1  89 f8 07 9a          CMP    R9A, #07F8
5AD5  d1 05                JNH    5ADC
5AD7  b1 ff 9c             LDB    R9C, #FF
5ADA  20 06                SJMP   5AE2
5ADC  09 02 68             SHL    R68, #02
5ADF  c4 9c 69             STB    R9C, R69

; Read one of two sample buffers
5B95  b3 01 a7 01 68       LDB    R68, [01A7]
5B9A  36 10 f8             JBC    R10.6, 5B95
5B9D  41 01 00 68 70       AND    R70, R68, #0001
5BA2  df 03                JE     5BA7
5BA4  ad 03 70             LDBZE  R70, #03
5BA7  b3 71 a8 01 68       LDB    R68, [R70+1A8]
5BAC  36 10 f8             JBC    R10.6, 5BA7
5BAF  ac 68 6c             LDBZE  R6C, R68
5BB2  b3 71 a9 01 68       LDB    R68, [R70+1A9]
5BB7  36 10 f8             JBC    R10.6, 5BB2
5BBA  b0 68 6a             LDB    R6A, R68
5BBD  b3 71 aa 01 68       LDB    R68, [R70+1AA]
5BC2  36 10 f8             JBC    R10.6, 5BBD
5BC5  b0 68 6b             LDB    R6B, R68
5BC8  a0 6a 70             LD     R70, R6A
5BCB  01 72                CLR    R72
5BCD  88 00 6c             CMP    R6C, R00
5BD0  df 2f                JE     5C01
5BD2  8c 6c 70             DIVU   R70, R6C
; 0296 = sample sum / count. R6A still holds sum.
5BD5  c3 01 96 02 70       ST     [0296], R70
5BDA  01 68                CLR    R68
5BDC  01 6e                CLR    R6E
5BDE  6c 9a 6c             MULU   R6C, R9A
5BE1  88 00 6e             CMP    R6E, R00
5BE4  df 06                JE     5BEC
5BE6  0c 01 6c             SHRL   R6C, #01
5BE9  0c 01 68             SHRL   R68, #01
5BEC  8c 6c 68             DIVU   R68, R6C
5BEF  d5 04                JNV    5BF5
5BF1  a1 ff ff 68          LD     R68, #FFFF
5BF5  64 68 68             ADD    R68, R68
5BF8  d3 04                JNC    5BFE
5BFA  a1 ff ff 68          LD     R68, #FFFF
; Unfiltered load word
5BFE  c0 9e 68             ST     R9E, R68

5DB7  79 2e 68             SUBB   R68, #2E
5DBA  d3 05                JNC    5DC1
5DBC  b0 00 76             LDB    R76, R00
5DBF  20 3e                SJMP   5DFF
; Phase measurement in sixteenths of a period
5DC1  13 68                NEGB   R68
5DC3  19 04 68             SHLB   R68, #04
5DC6  b0 68 76             LDB    R76, R68
5DC9  b3 01 27 01 68       LDB    R68, [0127]
5DCE  36 10 f8             JBC    R10.6, 5DC9
5DD1  71 01 68             ANDB   R68, #01
5DD4  11 69                CLRB   R69
5DD6  64 68 68             ADD    R68, R68
5DD9  b3 69 28 01 6a       LDB    R6A, [R68+128]
5DDE  36 10 f8             JBC    R10.6, 5DD9
5DE1  07 68                INC    R68
5DE3  b3 69 28 01 6b       LDB    R6B, [R68+128]
5DE8  36 10 f8             JBC    R10.6, 5DE3
5DEB  c0 6c 6a             ST     R6C, R6A
5DEE  c0 6a 00             ST     R6A, R00
5DF1  a3 01 2a 07 68       LD     R68, [072A]
5DF6  0d 04 68             SHLL   R68, #04
5DF9  8c 6c 68             DIVU   R68, R6C
5DFC  78 68 76             SUBB   R76, R68
5DFF  c7 01 28 07 76       STB    [0728], R76
5E04  b3 01 41 0c 74       LDB    R74, [0C41]
5E09  5b 01 2c 07 74 68    SUBB   R68, R74, [072C]
5E0F  db 02                JC     5E13
5E11  11 68                CLRB   R68
5E13  98 68 76             CMPB   R76, R68
5E16  d3 56                JNC    5E6E
5E18  57 01 2c 07 74 68    ADDB   R68, R74, [072C]
5E1E  d3 03                JNC    5E23
5E20  b1 ff 68             LDB    R68, #FF
5E23  88 68 76             CMP    R76, R68
5E26  d1 39                JNH    5E61
; Second phase window center adds 66 counts
5E28  77 85 cf 00 74       ADDB   R74, [R84+CF]
5E2D  d3 03                JNC    5E32
5E2F  b1 ff 74             LDB    R74, #FF
5E32  57 01 2d 07 74 68    ADDB   R68, R74, [072D]
5E38  d3 03                JNC    5E3D
5E3A  b1 ff 68             LDB    R68, #FF
5E3D  98 68 76             CMPB   R76, R68
5E40  d9 2c                JH     5E6E
5E42  5b 01 2d 07 74 68    SUBB   R68, R74, [072D]
5E48  db 02                JC     5E4C
5E4A  11 68                CLRB   R68
5E4C  98 68 76             CMPB   R76, R68
5E4F  d3 1d                JNC    5E6E
; RC9.2 marks second phase window
5E51  91 04 c9             ORB    RC9, #04
5E54  71 f7 c9             ANDB   RC9, #F7
5E57  b3 01 45 02 68       LDB    R68, [0245]
5E5C  91 80 68             ORB    R68, #80
5E5F  20 1b                SJMP   5E7C
5E61  71 f3 c9             ANDB   RC9, #F3
5E64  b3 01 45 02 68       LDB    R68, [0245]
5E69  71 7f 68             ANDB   R68, #7F
5E6C  20 0e                SJMP   5E7C
5E6E  91 08 c9             ORB    RC9, #08
5E71  71 fb c9             ANDB   RC9, #FB
5E74  b3 01 45 02 68       LDB    R68, [0245]
5E79  71 7f 68             ANDB   R68, #7F
5E7C  c7 01 45 02 68       STB    [0245], R68

; Consume base ignition byte, follow mode-specific corrections
63AB  b3 01 d6 02 69       LDB    R69, [02D6]
63B0  37 b8 1c             JBC    RB8.7, 63CF
63B3  57 01 e6 02 1b 6a    ADDB   R6A, R1B, [02E6]
63B9  37 6a 09             JBC    R6A.7, 63C5
63BC  74 6a 69             ADDB   R69, R6A
63BF  db 0c                JC     63CD
63C1  11 69                CLRB   R69
63C3  20 08                SJMP   63CD
63C5  74 6a 69             ADDB   R69, R6A
63C8  d3 03                JNC    63CD
63CA  b1 ff 69             LDB    R69, #FF
63CD  21 0a                SJMP   64D9
63CF  33 b8 1c             JBC    RB8.3, 63EE
63D2  57 01 e0 02 1b 6a    ADDB   R6A, R1B, [02E0]
63D8  37 6a 09             JBC    R6A.7, 63E4
63DB  74 6a 69             ADDB   R69, R6A
63DE  db 0c                JC     63EC
63E0  11 69                CLRB   R69
63E2  20 08                SJMP   63EC
63E4  74 6a 69             ADDB   R69, R6A
63E7  d3 03                JNC    63EC
63E9  b1 ff 69             LDB    R69, #FF
63EC  20 46                SJMP   6434
63EE  57 01 ef 02 1b 6a    ADDB   R6A, R1B, [02EF]
63F4  37 6a 09             JBC    R6A.7, 6400
63F7  74 6a 69             ADDB   R69, R6A
63FA  db 0c                JC     6408
63FC  11 69                CLRB   R69
63FE  20 08                SJMP   6408
6400  74 6a 69             ADDB   R69, R6A
6403  d3 03                JNC    6408
6405  b1 ff 69             LDB    R69, #FF
6408  31 a8 27             JBC    RA8.1, 6432
640B  b3 01 ee 02 6b       LDB    R6B, [02EE]
6410  77 01 f0 02 6b       ADDB   R6B, [02F0]
6415  db 1b                JC     6432
6417  79 80 6b             SUBB   R6B, #80
641A  54 6b 1b 6a          ADDB   R6A, R1B, R6B
641E  37 6a 09             JBC    R6A.7, 642A
6421  74 6a 69             ADDB   R69, R6A
6424  db 0c                JC     6432
6426  11 69                CLRB   R69
6428  20 08                SJMP   6432
642A  74 6a 69             ADDB   R69, R6A
642D  d3 03                JNC    6432
642F  b1 ff 69             LDB    R69, #FF
6432  20 48                SJMP   647C
6434  37 cb 1c             JBC    RCB.7, 6453
6437  57 01 de 02 1b 6a    ADDB   R6A, R1B, [02DE]
643D  37 6a 09             JBC    R6A.7, 6449
6440  74 6a 69             ADDB   R69, R6A
6443  db 0c                JC     6451
6445  11 69                CLRB   R69
6447  20 08                SJMP   6451
6449  74 6a 69             ADDB   R69, R6A
644C  d3 03                JNC    6451
644E  b1 ff 69             LDB    R69, #FF
6451  20 24                SJMP   6477
6453  31 af 21             JBC    RAF.1, 6477
6456  9b 01 8f 02 9c       CMPB   R9C, [028F]
645B  d1 1a                JNH    6477
645D  57 01 e3 02 1b 6a    ADDB   R6A, R1B, [02E3]
6463  37 6a 09             JBC    R6A.7, 646F
6466  74 6a 69             ADDB   R69, R6A
6469  db 0c                JC     6477
646B  11 69                CLRB   R69
646D  20 08                SJMP   6477
646F  74 6a 69             ADDB   R69, R6A
6472  d3 03                JNC    6477
6474  b1 ff 69             LDB    R69, #FF
6477  c7 01 df 02 69       STB    [02DF], R69

64D9  b3 01 f1 02 6c       LDB    R6C, [02F1]
64DE  74 6c 69             ADDB   R69, R6C
64E1  d3 03                JNC    64E6
64E3  b1 ff 69             LDB    R69, #FF
; Post-start correction gates
64E6  31 b9 40             JBC    RB9.1, 6529
64E9  3f b8 3d             JBS    RB8.7, 6529
64EC  3b bb 1d             JBS    RBB.3, 650C
64EF  a3 01 0c 03 6a       LD     R6A, [030C]
; Recovery adds 0x0044 per eligible pass up to 0x8000
64F4  67 87 5e 00 6a       ADD    R6A, [R86+5E]
64F9  88 1a 6a             CMP    R6A, R1A
64FC  d1 09                JNH    6507
64FE  a0 1a 6a             LD     R6A, R1A
6501  71 fd b9             ANDB   RB9, #FD
6504  71 ef bb             ANDB   RBB, #EF
6507  c3 01 0c 03 6a       ST     [030C], R6A
650C  3a c2 1a             JBS    RC2.2, 6529
; Apply high byte minus 128 with saturation
650F  57 01 0d 03 1b 6a    ADDB   R6A, R1B, [030D]
6515  37 6a 09             JBC    R6A.7, 6521
6518  74 6a 69             ADDB   R69, R6A
651B  db 0c                JC     6529
651D  11 69                CLRB   R69
651F  20 08                SJMP   6529
6521  74 6a 69             ADDB   R69, R6A
6524  d3 03                JNC    6529
6526  b1 ff 69             LDB    R69, #FF
6529  b3 01 fa 0c 6a       LDB    R6A, [0CFA]
652E  73 01 7d 0c 6a       ANDB   R6A, [0C7D]
6533  36 6a 1a             JBC    R6A.6, 6550
6536  57 85 dd 00 1b 6a    ADDB   R6A, R1B, [R84+DD]
653C  37 6a 09             JBC    R6A.7, 6548
653F  74 6a 69             ADDB   R69, R6A
6542  db 0c                JC     6550
6544  11 69                CLRB   R69
6546  20 08                SJMP   6550
6548  74 6a 69             ADDB   R69, R6A
654B  d3 03                JNC    6550
654D  b1 ff 69             LDB    R69, #FF

; Save limited result, complement upper byte for shared 012D
6687  c3 01 d8 02 68       ST     [02D8], R68
668C  12 69                NOTB   R69
668E  b0 69 68             LDB    R68, R69
6691  c7 01 2d 01 68       STB    [012D], R68
6696  36 10 f8             JBC    R10.6, 6691
6699  ac 99 6c             LDBZE  R6C, R99
669C  af 6d 54 5a 6c       LDBZE  R6C, [R6C+5A54]
66A1  44 88 6c 6e          ADD    R6E, R6C, R88
66A5  b3 6f 0b 00 69       LDB    R69, [R6E+0B]
66AA  37 b8 02             JBC    RB8.7, 66AF
66AD  20 25                SJMP   66D4
66AF  44 6c 6c 70          ADD    R70, R6C, R6C
66B3  47 71 f2 02 1a 6a    ADD    R6A, R1A, [R70+2F2]
66B9  3f 69 0d             JBS    R69.7, 66C9
66BC  74 6b 69             ADDB   R69, R6B
66BF  99 80 69             CMPB   R69, #80
66C2  d7 10                JNE    66D4
66C4  b1 81 69             LDB    R69, #81
66C7  20 0b                SJMP   66D4
66C9  74 6b 69             ADDB   R69, R6B
66CC  99 81 69             CMPB   R69, #81
66CF  db 03                JC     66D4
66D1  b1 81 69             LDB    R69, #81
66D4  c7 6d 01 03 69       STB    [R6C+301], R69
66D9  13 69                NEGB   R69
66DB  b0 69 68             LDB    R68, R69
66DE  c7 6d 2e 01 68       STB    [R6C+12E], R68
66E3  36 10 f8             JBC    R10.6, 66DE
66E6  ac 99 6c             LDBZE  R6C, R99
66E9  b3 6d 01 03 72       LDB    R72, [R6C+301]
66EE  3f 72 0c             JBS    R72.7, 66FD
66F1  77 01 d9 02 72       ADDB   R72, [02D9]
66F6  d3 14                JNC    670C
66F8  b1 ff 72             LDB    R72, #FF
66FB  20 0f                SJMP   670C
66FD  13 72                NEGB   R72
66FF  b3 01 d9 02 68       LDB    R68, [02D9]
6704  58 72 68 72          SUBB   R72, R68, R72
6708  db 02                JC     670C
670A  11 72                CLRB   R72
670C  7b 01 f1 02 72       SUBB   R72, [02F1]
6711  db 02                JC     6715
6713  11 72                CLRB   R72
6715  12 72                NOTB   R72
; Per-cylinder diagnostic byte, cylinder 1 read at 47DA
6717  c7 6d 47 02 72       STB    [R6C+247], R72
671C  e7 73 3f             LJMP   A692

68FA  db 06                JC     6902
68FC  58 9d a9 68          SUBB   R68, RA9, R9D
6900  20 04                SJMP   6906
6902  58 a9 9d 68          SUBB   R68, R9D, RA9
6906  9b 85 79 00 68       CMPB   R68, [R84+79]
690B  d3 03                JNC    6910
; RA9 follows R9D after the hysteresis test
690D  b0 9d a9             LDB    RA9, R9D

; Alternate low-speed ignition table DB8A via 069C, axes R9C and RA1
8C66  b3 01 9c 00 68       LDB    R68, [009C]
8C6B  a3 01 9c 06 6e       LD     R6E, [069C]
8C70  69 02 00 6e          SUB    R6E, #0002
8C74  ef 09 c7             LCALL  5380
8C77  b3 01 a1 00 68       LDB    R68, [00A1]
8C7C  a3 01 9c 06 6e       LD     R6E, [069C]
8C81  69 04 00 6e          SUB    R6E, #0004
8C85  ef 31 c7             LCALL  53B9
8C88  a3 01 9c 06 6e       LD     R6E, [069C]
8C8D  ef c1 c8             LCALL  5551
8C90  c7 01 d6 02 6c       STB    [02D6], R6C

; Load bypass and filter selection
8EA0  99 ab 9d             CMPB   R9D, #AB
8EA3  d3 02                JNC    8EA7
8EA5  20 98                SJMP   8F3F
8EA7  37 b8 0f             JBC    RB8.7, 8EB9
8EAA  c0 a0 9e             ST     RA0, R9E
8EAD  c3 01 d4 02 9e       ST     [02D4], R9E
8EB2  c7 01 d1 02 00       STB    [02D1], R00
8EB7  20 d4                SJMP   8F8D
8EB9  36 b9 28             JBC    RB9.6, 8EE4
8EBC  b0 9d 68             LDB    R68, R9D
8EBF  a3 01 1e 06 6e       LD     R6E, [061E]
8EC4  69 02 00 6e          SUB    R6E, #0002
8EC8  ef b5 c4             LCALL  5380
8ECB  b0 a1 68             LDB    R68, RA1
8ECE  a3 01 1e 06 6e       LD     R6E, [061E]
8ED3  69 04 00 6e          SUB    R6E, #0004
8ED7  ef df c4             LCALL  53B9
8EDA  a3 01 1e 06 6e       LD     R6E, [061E]
8EDF  ef 6f c6             LCALL  5551
8EE2  20 4b                SJMP   8F2F
8EE4  33 b9 07             JBC    RB9.3, 8EEE
8EE7  b3 85 53 00 6c       LDB    R6C, [R84+53]
8EEC  20 41                SJMP   8F2F
8EEE  3d b9 0a             JBS    RB9.5, 8EFB
8EF1  33 b8 15             JBC    RB8.3, 8F09
8EF4  9b 01 43 02 00       CMPB   R00, [0243]
8EF9  df 07                JE     8F02
8EFB  b3 85 55 00 6c       LDB    R6C, [R84+55]
8F00  20 2d                SJMP   8F2F
8F02  b3 85 54 00 6c       LDB    R6C, [R84+54]
8F07  20 26                SJMP   8F2F
8F09  b0 9d 68             LDB    R68, R9D
8F0C  a3 01 1c 06 6e       LD     R6E, [061C]
8F11  69 02 00 6e          SUB    R6E, #0002
8F15  ef 68 c4             LCALL  5380
8F18  b0 a1 68             LDB    R68, RA1
8F1B  a3 01 1c 06 6e       LD     R6E, [061C]
8F20  69 04 00 6e          SUB    R6E, #0004
8F24  ef 92 c4             LCALL  53B9
8F27  a3 01 1c 06 6e       LD     R6E, [061C]
8F2C  ef 22 c6             LCALL  5551
8F2F  33 b6 08             JBC    RB6.3, 8F3A
8F32  74 6c 6c             ADDB   R6C, R6C
8F35  d3 03                JNC    8F3A
8F37  b1 ff 6c             LDB    R6C, #FF
8F3A  c7 01 d2 02 6c       STB    [02D2], R6C
8F3F  11 70                CLRB   R70
8F41  b3 01 d2 02 71       LDB    R71, [02D2]
8F46  a3 01 d4 02 6e       LD     R6E, [02D4]
8F4B  88 6e 9e             CMP    R9E, R6E
8F4E  d3 0e                JNC    8F5E
8F50  48 6e 9e 6c          SUB    R6C, R9E, R6E
8F54  4c 70 6c 68          MULU   R68, R6C, R70
8F58  44 6a 6e 74          ADD    R74, R6E, R6A
8F5C  20 0c                SJMP   8F6A
8F5E  48 9e 6e 6c          SUB    R6C, R6E, R9E
8F62  4c 70 6c 68          MULU   R68, R6C, R70
8F66  48 6a 6e 74          SUB    R74, R6E, R6A
8F6A  c3 01 d4 02 74       ST     [02D4], R74
8F6F  35 c5 03             JBC    RC5.5, 8F75
8F72  ef 2d a1             LCALL  30A2
8F75  48 a0 74 6a          SUB    R6A, R74, RA0
8F79  db 02                JC     8F7D
8F7B  03 6a                NEG    R6A
8F7D  64 6a 6a             ADD    R6A, R6A
8F80  d3 03                JNC    8F85
8F82  b1 ff 6b             LDB    R6B, #FF
8F85  c7 01 d1 02 6b       STB    [02D1], R6B
; RA1 = high byte of RA0
8F8A  c0 a0 74             ST     RA0, R74
8F8D  e7 02 17             LJMP   A692

; Start state, branch at 32 rpm
92DD  89 20 00 9a          CMP    R9A, #0020
92E1  db 30                JC     9313
92E3  a0 1a a2             LD     RA2, R1A
92E6  b1 01 b8             LDB    RB8, #01
92E9  11 b9                CLRB   RB9
92EB  a1 dd 92 90          LD     R90, #92DD
92EF  b3 01 3e 02 68       LDB    R68, [023E]
92F4  a3 01 78 06 6e       LD     R6E, [0678]
92F9  69 02 00 6e          SUB    R6E, #0002
92FD  ef 80 c0             LCALL  5380
9300  a3 01 78 06 6e       LD     R6E, [0678]
9305  ef 1e c2             LCALL  5526
9308  c3 01 de 04 6c       ST     [04DE], R6C
930D  ef 38 0a             LCALL  9D48
9310  e7 27 0a             LJMP   9D3A
9313  91 80 b8             ORB    RB8, #80
9316  71 fe b8             ANDB   RB8, #FE
9319  91 02 ba             ORB    RBA, #02
931C  35 4b 03             JBC    R4B.5, 9322
931F  ef cd b9             LCALL  4CEF
9322  b1 18 68             LDB    R68, #18
9325  ef 96 2c             LCALL  BFBE
9328  3a bb 06             JBS    RBB.2, 9331
932B  71 fb c8             ANDB   RC8, #FB
932E  c4 0f c8             STB    R0F, RC8
9331  35 b4 16             JBC    RB4.5, 934A
9334  91 80 ba             ORB    RBA, #80
9337  fa                   DI
9338  a1 ac 8f 24          LD     R24, #8FAC
933C  c3 57 9e 04 24       ST     [R56+49E], R24
9341  65 02 00 56          ADD    R56, #0002
9345  61 3e 00 56          AND    R56, #003E
9349  fb                   EI
934A  a0 1a a2             LD     RA2, R1A
934D  b3 01 3e 02 68       LDB    R68, [023E]
9352  a3 01 5e 06 6e       LD     R6E, [065E]
9357  69 02 00 6e          SUB    R6E, #0002
935B  ef 22 c0             LCALL  5380
935E  a3 01 5e 06 6e       LD     R6E, [065E]
9363  ef d4 c1             LCALL  553A
9366  64 1a 6c             ADD    R6C, R1A
9369  c3 01 32 03 6c       ST     [0332], R6C
936E  b3 01 3e 02 68       LDB    R68, [023E]
; D4FC start duration curve, step lookup
9373  a3 01 0c 06 6e       LD     R6E, [060C]
9378  69 02 00 6e          SUB    R6E, #0002
937C  ef f4 c0             LCALL  5473
937F  a3 01 0c 06 6e       LD     R6E, [060C]
9384  ef 44 c2             LCALL  55CB
9387  c7 01 f5 04 6c       STB    [04F5], R6C
; Set RBB.3 and RB9.1, schedule task 14h
938C  91 38 bb             ORB    RBB, #38
938F  91 02 b9             ORB    RB9, #02
9392  b1 14 68             LDB    R68, #14
9395  a1 0a 00 6a          LD     R6A, #000A
9399  ef 3c 2b             LCALL  BED8
939C  91 40 c3             ORB    RC3, #40
939F  91 10 b0             ORB    RB0, #10
93A2  20 9d                SJMP   9441

; Queue C340
9BF1  fa                   DI
9BF2  a1 40 c3 24          LD     R24, #C340
9BF6  c3 51 5e 04 24       ST     [R50+45E], R24
9BFB  65 02 00 50          ADD    R50, #0002
9BFF  61 3e 00 50          AND    R50, #003E
9C03  fb                   EI

9C87  fa                   DI
; Queue rev limiter task A056
9C88  a1 56 a0 24          LD     R24, #A056
9C8C  c3 51 5e 04 24       ST     [R50+45E], R24
9C91  65 02 00 50          ADD    R50, #0002
9C95  61 3e 00 50          AND    R50, #003E
9C99  fb                   EI

9C9D  fa                   DI
9C9E  a1 ab 63 24          LD     R24, #63AB
9CA2  c3 51 5e 04 24       ST     [R50+45E], R24
9CA7  65 02 00 50          ADD    R50, #0002
9CAB  61 3e 00 50          AND    R50, #003E
9CAF  fb                   EI

A056  fd                   NOP
A057  fd                   NOP
A058  fd                   NOP
A059  fd                   NOP
A05A  fd                   NOP
A05B  fd                   NOP
A05C  fd                   NOP
A05D  fd                   NOP
A05E  fd                   NOP
A05F  fd                   NOP
; Select entry threshold in R6C, 32 rpm per count
A060  36 c5 03             JBC    RC5.6, A066
A063  3d c5 4c             JBS    RC5.5, A0B2
A066  b3 01 fa 0c 68       LDB    R68, [0CFA]
A06B  73 01 7d 0c 68       ANDB   R68, [0C7D]
A070  3e 68 3f             JBS    R68.6, A0B2
A073  b3 01 78 0c 68       LDB    R68, [0C78]
A078  93 01 ff 0c 68       ORB    R68, [0CFF]
A07D  3e 68 39             JBS    R68.6, A0B9
A080  34 c5 08             JBC    RC5.4, A08B
A083  b3 01 dc 0c 68       LDB    R68, [0CDC]
A088  39 68 0b             JBS    R68.1, A096
A08B  b3 01 e1 0c 68       LDB    R68, [0CE1]
A090  36 68 3c             JBC    R68.6, A0CF
A093  30 68 39             JBC    R68.0, A0CF
A096  3e c5 19             JBS    RC5.6, A0B2
; Interpolate CFEC via RAM pointer 05DE using R33
A099  b0 33 68             LDB    R68, R33
A09C  a3 01 de 05 6e       LD     R6E, [05DE]
A0A1  69 02 00 6e          SUB    R6E, #0002
A0A5  ef d8 b2             LCALL  5380
A0A8  a3 01 de 05 6e       LD     R6E, [05DE]
A0AD  ef 76 b4             LCALL  5526
A0B0  20 22                SJMP   A0D4
; CE9E reduced entry
A0B2  b3 85 58 00 6c       LDB    R6C, [R84+58]
A0B7  20 1b                SJMP   A0D4
; CE9F alternate entry
A0B9  b3 85 59 00 6c       LDB    R6C, [R84+59]
A0BE  20 14                SJMP   A0D4

; CE9D normal entry
A0CF  b3 85 57 00 6c       LDB    R6C, [R84+57]
; Check for low-speed reset using CEBD
A0D4  9b 85 77 00 9d       CMPB   R9D, [R84+77]
A0D9  db 32                JC     A10D
A0DB  3a bc 03             JBS    RBC.2, A0E1
A0DE  30 bb 2c             JBC    RBB.0, A10D
A0E1  9b 85 77 00 6c       CMPB   R6C, [R84+77]
A0E6  d1 25                JNH    A10D
A0E8  b3 01 bc 00 68       LDB    R68, [00BC]
A0ED  71 f8 68             ANDB   R68, #F8
A0F0  c7 01 bc 00 68       STB    [00BC], R68
A0F5  c7 01 b8 03 00       STB    [03B8], R00
A0FA  b0 bb 68             LDB    R68, RBB
A0FD  71 fc 68             ANDB   R68, #FC
A100  c4 bb 68             STB    RBB, R68
A103  c7 01 b6 03 00       STB    [03B6], R00
A108  ef 9c 0f             LCALL  B0A7
A10B  20 a9                SJMP   A1B6
A10D  38 bb 02             JBS    RBB.0, A112
A110  20 84                SJMP   A196
; CEA2 rapid escalation bypasses delay while active
A112  9b 85 5c 00 9d       CMPB   R9D, [R84+5C]
A117  db 20                JC     A139
; Subtract CEA1 with a floor of zero. Equal bin holds stage and timer.
A119  5b 85 5b 00 6c 68    SUBB   R68, R6C, [R84+5B]
A11F  db 02                JC     A123
A121  11 68                CLRB   R68
A123  98 68 9d             CMPB   R9D, R68
A126  d3 2a                JNC    A152
A128  d7 02                JNE    A12C
A12A  20 8a                SJMP   A1B6
A12C  91 02 bb             ORB    RBB, #02
A12F  a3 01 b4 03 68       LD     R68, [03B4]
A134  88 00 68             CMP    R68, R00
A137  d7 4b                JNE    A184
; Raise request 03B6 by one, limited to six
A139  91 02 bb             ORB    RBB, #02
A13C  b3 01 b6 03 6a       LDB    R6A, [03B6]
A141  99 06 6a             CMPB   R6A, #06
A144  db 37                JC     A17D
A146  17 6a                INCB   R6A
A148  c7 01 b6 03 6a       STB    [03B6], R6A
A14D  ef 57 0f             LCALL  B0A7
A150  20 2b                SJMP   A17D
; First recovery step bypasses delay
A152  31 bb 05             JBC    RBB.1, A15A
A155  71 fd bb             ANDB   RBB, #FD
A158  20 0a                SJMP   A164
A15A  a3 01 b4 03 68       LD     R68, [03B4]
A15F  88 00 68             CMP    R68, R00
A162  d7 20                JNE    A184
A164  b3 01 b6 03 6a       LDB    R6A, [03B6]
A169  98 6a 00             CMPB   R00, R6A
A16C  d7 05                JNE    A173
A16E  71 fe bb             ANDB   RBB, #FE
A171  20 02                SJMP   A175
A173  15 6a                DECB   R6A
A175  c7 01 b6 03 6a       STB    [03B6], R6A
A17A  ef 2a 0f             LCALL  B0A7
; Reload the 16-bit counter from CDFE
A17D  a3 87 26 00 68       LD     R68, [R86+26]
A182  20 0b                SJMP   A18F
; Decrement once, twice when RB6.3 is set
A184  05 68                DEC    R68
A186  33 b6 06             JBC    RB6.3, A18F
A189  05 68                DEC    R68
A18B  db 02                JC     A18F
A18D  01 68                CLR    R68
A18F  c3 01 b4 03 68       ST     [03B4], R68
A194  20 20                SJMP   A1B6
; Inactive. Request stage 1 at or above the selected limit.
A196  98 6c 9d             CMPB   R9D, R6C
A199  d3 1b                JNC    A1B6
A19B  91 03 bb             ORB    RBB, #03
A19E  b1 01 6a             LDB    R6A, #01
A1A1  c7 01 b6 03 6a       STB    [03B6], R6A
A1A6  ef fe 0e             LCALL  B0A7
A1A9  a3 87 26 00 68       LD     R68, [R86+26]
A1AE  c3 01 b4 03 68       ST     [03B4], R68
A1B3  71 bf a4             ANDB   RA4, #BF
A1B6  e7 d9 04             LJMP   A692

A6C8  b0 9c 68             LDB    R68, R9C
A6CB  a3 01 66 06 6e       LD     R6E, [0666]
A6D0  69 02 00 6e          SUB    R6E, #0002
A6D4  ef a9 ac             LCALL  5380
A6D7  b3 01 3e 02 68       LDB    R68, [023E]
A6DC  a3 01 66 06 6e       LD     R6E, [0666]
A6E1  69 04 00 6e          SUB    R6E, #0004
A6E5  ef d1 ac             LCALL  53B9
A6E8  a3 01 6e 06 6e       LD     R6E, [066E]
A6ED  ef 36 ae             LCALL  5526
A6F0  c7 01 d6 02 6c       STB    [02D6], R6C

; Combine requests and send the resulting stage to 01D3
B0A7  11 6c                CLRB   R6C
B0A9  38 b6 0b             JBS    RB6.0, B0B7
B0AC  3a bb 0d             JBS    RBB.2, B0BC
B0AF  38 bb 0f             JBS    RBB.0, B0C1
B0B2  3a bc 22             JBS    RBC.2, B0D7
B0B5  20 25                SJMP   B0DC
B0B7  b1 06 6c             LDB    R6C, #06
B0BA  20 39                SJMP   B0F5
B0BC  b1 06 6c             LDB    R6C, #06
B0BF  20 23                SJMP   B0E4
B0C1  32 bc 0c             JBC    RBC.2, B0D0
B0C4  b3 01 b8 03 68       LDB    R68, [03B8]
B0C9  9b 01 b6 03 68       CMPB   R68, [03B6]
B0CE  d9 07                JH     B0D7
B0D0  b3 01 b6 03 6c       LDB    R6C, [03B6]
B0D5  20 05                SJMP   B0DC
B0D7  b3 01 b8 03 6c       LDB    R6C, [03B8]
B0DC  3b c0 0d             JBS    RC0.3, B0EC
B0DF  99 06 6c             CMPB   R6C, #06
B0E2  d3 0b                JNC    B0EF
B0E4  91 04 c8             ORB    RC8, #04
B0E7  c4 0f c8             STB    R0F, RC8
B0EA  20 09                SJMP   B0F5
B0EC  b1 06 6c             LDB    R6C, #06
B0EF  71 fb c8             ANDB   RC8, #FB
B0F2  c4 0f c8             STB    R0F, RC8
B0F5  c7 01 b9 03 6c       STB    [03B9], R6C
B0FA  b0 6c 68             LDB    R68, R6C
B0FD  c7 01 d3 01 68       STB    [01D3], R68
B102  36 10 f8             JBC    R10.6, B0FD
B105  f0                   RET

B1BE  b3 01 9d 00 68       LDB    R68, [009D]
B1C3  b3 01 11 05 69       LDB    R69, [0511]
B1C8  b3 85 a5 00 70       LDB    R70, [R84+A5]
B1CD  b3 85 a6 00 71       LDB    R71, [R84+A6]
; Diagnostic ID 81, engine temperature
B1D2  b1 51 6b             LDB    R6B, #51
B1D5  b1 00 6d             LDB    R6D, #00
B1D8  b1 02 6f             LDB    R6F, #02
B1DB  a1 4f 0c 72          LD     R72, #0C4F
B1DF  ef 67 a4             LCALL  5649
B1E2  c7 01 50 0c 6a       STB    [0C50], R6A
B1E7  c7 01 fc 06 6c       STB    [06FC], R6C
B1EC  b3 01 3e 02 68       LDB    R68, [023E]
B1F1  a3 01 08 06 6e       LD     R6E, [0608]
B1F6  69 02 00 6e          SUB    R6E, #0002
B1FA  ef 83 a1             LCALL  5380
B1FD  a3 01 08 06 6e       LD     R6E, [0608]
B202  ef 21 a3             LCALL  5526
B205  c7 01 ef 02 6c       STB    [02EF], R6C
; D4DA coolant weight to 030E
B20A  b3 01 3e 02 68       LDB    R68, [023E]
B20F  a3 01 06 06 6e       LD     R6E, [0606]
B214  69 02 00 6e          SUB    R6E, #0002
B218  ef 65 a1             LCALL  5380
B21B  a3 01 06 06 6e       LD     R6E, [0606]
B220  ef 03 a3             LCALL  5526
B223  c7 01 0e 03 6c       STB    [030E], R6C

B72E  b3 01 3e 02 68       LDB    R68, [023E]
B733  9b 85 b4 00 68       CMPB   R68, [R84+B4]
B738  d1 02                JNH    B73C
B73A  20 92                SJMP   B7CE
B73C  32 c2 14             JBC    RC2.2, B753
B73F  9b 85 64 00 a9       CMPB   RA9, [R84+64]
B744  db 02                JC     B748
B746  20 86                SJMP   B7CE
B748  9b 85 5e 00 a9       CMPB   RA9, [R84+5E]
B74D  d3 02                JNC    B751
B74F  20 7d                SJMP   B7CE
B751  20 55                SJMP   B7A8
; VANOS thresholds D704 and D70E referenced to RA9
B753  b0 a9 68             LDB    R68, RA9
B756  a3 01 18 06 6e       LD     R6E, [0618]
B75B  69 02 00 6e          SUB    R6E, #0002
B75F  ef 1e 9c             LCALL  5380
B762  b3 01 3e 02 77       LDB    R77, [023E]
B767  9b 85 b5 00 77       CMPB   R77, [R84+B5]
B76C  d1 1d                JNH    B78B
B76E  a3 01 18 06 6e       LD     R6E, [0618]
B773  ef b0 9d             LCALL  5526
B776  98 6c a1             CMPB   RA1, R6C
B779  db 2d                JC     B7A8
B77B  7b 85 4a 00 6c       SUBB   R6C, [R84+4A]
B780  db 02                JC     B784
B782  11 6c                CLRB   R6C
B784  98 6c a1             CMPB   RA1, R6C
B787  d3 45                JNC    B7CE
B789  20 7f                SJMP   B80A
B78B  a3 01 1a 06 6e       LD     R6E, [061A]
B790  ef 93 9d             LCALL  5526
B793  98 6c a1             CMPB   RA1, R6C
B796  db 10                JC     B7A8
B798  7b 85 4a 00 6c       SUBB   R6C, [R84+4A]
B79D  db 02                JC     B7A1
B79F  11 6c                CLRB   R6C
B7A1  98 6c a1             CMPB   RA1, R6C
B7A4  d3 28                JNC    B7CE
B7A6  20 62                SJMP   B80A
B7A8  b3 85 b6 00 68       LDB    R68, [R84+B6]
B7AD  c7 01 2f 07 68       STB    [072F], R68
B7B2  38 c9 55             JBS    RC9.0, B80A
B7B5  71 df c9             ANDB   RC9, #DF
B7B8  b1 1a 68             LDB    R68, #1A
B7BB  a3 87 4e 00 6a       LD     R6A, [R86+4E]
B7C0  ef 15 07             LCALL  BED8
B7C3  71 fe c8             ANDB   RC8, #FE
B7C6  91 01 c9             ORB    RC9, #01
B7C9  c4 0f c8             STB    R0F, RC8
B7CC  20 3c                SJMP   B80A
B7CE  30 c9 39             JBC    RC9.0, B80A
B7D1  71 df c9             ANDB   RC9, #DF
B7D4  9b 85 63 00 9d       CMPB   R9D, [R84+63]
B7D9  d1 18                JNH    B7F3
B7DB  3a c2 15             JBS    RC2.2, B7F3
B7DE  9b 01 2f 07 00       CMPB   R00, [072F]
B7E3  df 0e                JE     B7F3
B7E5  b3 01 2f 07 68       LDB    R68, [072F]
B7EA  15 68                DECB   R68
B7EC  c7 01 2f 07 68       STB    [072F], R68
B7F1  20 17                SJMP   B80A
B7F3  91 02 c9             ORB    RC9, #02
B7F6  b1 1a 68             LDB    R68, #1A
B7F9  a3 87 4e 00 6a       LD     R6A, [R86+4E]
B7FE  ef d7 06             LCALL  BED8
B801  91 01 c8             ORB    RC8, #01
B804  c4 0f c8             STB    R0F, RC8
B807  71 fe c9             ANDB   RC9, #FE

; Check command RC9.0 against observed state RC9.2 and invalid RC9.3
B8EA  b3 01 fa 0c 6a       LDB    R6A, [0CFA]
B8EF  51 0d c9 68          ANDB   R68, RC9, #0D
B8F3  df 0a                JE     B8FF
B8F5  95 05 68             XORB   R68, #05
B8F8  df 05                JE     B8FF
B8FA  b1 01 6e             LDB    R6E, #01
B8FD  20 02                SJMP   B901
B8FF  11 6e                CLRB   R6E
B901  b3 01 18 07 6c       LDB    R6C, [0718]
B906  98 00 6e             CMPB   R6E, R00
B909  d7 13                JNE    B91E
B90B  98 00 6c             CMPB   R6C, R00
B90E  df 03                JE     B913
B910  e0 6c 3e             DJNZ   R6C, B951
B913  36 6a 3b             JBC    R6A.6, B951
B916  71 bf 6a             ANDB   R6A, #BF
B919  91 80 6a             ORB    R6A, #80
B91C  20 2e                SJMP   B94C
B91E  36 6a 07             JBC    R6A.6, B928
B921  9b 85 20 00 6c       CMPB   R6C, [R84+20]
B926  db 2e                JC     B956
B928  b3 01 9d 00 68       LDB    R68, [009D]
B92D  b3 01 13 05 69       LDB    R69, [0513]
B932  b3 85 19 00 70       LDB    R70, [R84+19]
B937  b3 85 20 00 71       LDB    R71, [R84+20]
; Diagnostic ID 206, VANOS mechanics
B93C  b1 ce 6b             LDB    R6B, #CE
B93F  b1 00 6d             LDB    R6D, #00
B942  b1 24 6f             LDB    R6F, #24
B945  a1 f9 0c 72          LD     R72, #0CF9
B949  ef fd 9c             LCALL  5649
B94C  c7 01 fa 0c 6a       STB    [0CFA], R6A
B951  c7 01 18 07 6c       STB    [0718], R6C
B956  e7 58 ed             LJMP   A6B1

; Call program and calibration checks
C09F  ef f5 96             LCALL  5797

; Task 14h: decrement post-start counter, queue C4EC while active
C1F8  a3 01 f4 04 76       LD     R76, [04F4]
C1FD  69 0a 00 76          SUB    R76, #000A
C201  db 07                JC     C20A
C203  01 76                CLR    R76
C205  71 d7 bb             ANDB   RBB, #D7
C208  20 1c                SJMP   C226
C20A  fa                   DI
C20B  a1 ec c4 24          LD     R24, #C4EC
C20F  c3 57 9e 04 24       ST     [R56+49E], R24
C214  65 02 00 56          ADD    R56, #0002
C218  61 3e 00 56          AND    R56, #003E
C21C  fb                   EI
C21D  b1 14 68             LDB    R68, #14
C220  a1 0a 00 6a          LD     R6A, #000A
C224  2c b2                SCALL  BED8
C226  c3 01 f4 04 76       ST     [04F4], R76
C22B  e7 61 fc             LJMP   BE8F

C340  51 18 b2 68          ANDB   R68, RB2, #18
C344  df 03                JE     C349
C346  ef 3a 66             LCALL  2983
; RPM bracket from B, shared with A and D196
C349  b0 9d 68             LDB    R68, R9D
C34C  a3 01 02 06 6e       LD     R6E, [0602]
C351  69 02 00 6e          SUB    R6E, #0002
C355  ef 28 90             LCALL  5380
; Load bracket from B
C358  b0 a1 68             LDB    R68, RA1
C35B  a3 01 02 06 6e       LD     R6E, [0602]
C360  69 04 00 6e          SUB    R6E, #0004
C364  ef 52 90             LCALL  53B9
; Select B unless RC9.2 set and 0CFA.6 clear
C367  32 c9 12             JBC    RC9.2, C37C
C36A  b3 01 fa 0c 6a       LDB    R6A, [0CFA]
C36F  3e 6a 0a             JBS    R6A.6, C37C
; 0600 -> D32C, second cam window
C372  a3 01 00 06 6e       LD     R6E, [0600]
C377  ef d7 91             LCALL  5551
C37A  20 08                SJMP   C384
; 0602 -> D3F0, first window or fallback
C37C  a3 01 02 06 6e       LD     R6E, [0602]
C381  ef cd 91             LCALL  5551
; Ignition base to 02D6
C384  c7 01 d6 02 6c       STB    [02D6], R6C
; 05FC -> D196. Separate word result to 034C.
C389  a3 01 fc 05 6e       LD     R6E, [05FC]
C38E  ef fa 91             LCALL  558B
C391  c3 01 4c 03 6c       ST     [034C], R6C
C396  c7 01 bb 03 7c       STB    [03BB], R7C
C39B  c7 01 bc 03 7e       STB    [03BC], R7E
C3A0  c7 01 bd 03 80       STB    [03BD], R80
C3A5  c7 01 be 03 82       STB    [03BE], R82

; 0604 -> D4B4, RPM then load
C4EC  b0 9d 68             LDB    R68, R9D
C4EF  a3 01 04 06 6e       LD     R6E, [0604]
C4F4  69 02 00 6e          SUB    R6E, #0002
C4F8  ef 85 8e             LCALL  5380
C4FB  b0 a1 68             LDB    R68, RA1
C4FE  a3 01 04 06 6e       LD     R6E, [0604]
C503  69 04 00 6e          SUB    R6E, #0004
C507  ef af 8e             LCALL  53B9
C50A  a3 01 04 06 6e       LD     R6E, [0604]
C50F  ef 3f 90             LCALL  5551
; 030C = 0x8000 - ((128 - raw) & 255) * byte[030E]
C512  58 6c 1b 6c          SUBB   R6C, R1B, R6C
C516  7f 01 0e 03 6c       MULUB  R6C, [030E]
C51B  48 6c 1a 6c          SUB    R6C, R1A, R6C
C51F  c3 01 0c 03 6c       ST     [030C], R6C
C524  e7 8a e1             LJMP   A6B1
