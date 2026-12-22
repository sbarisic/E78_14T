; Intel 80C196KB, MS40.1 5112. Hex operands, destination first, file offsets.

; Select ADC input and dispatch channel task
1C10  fa                   DI
1C11  b0 76 68             LDB    R68, R76
1C14  91 08 68             ORB    R68, #08
1C17  b0 68 02             LDB    R02, R68
1C1A  64 76 76             ADD    R76, R76
1C1D  a3 77 00 1c 68       LD     R68, [R76+1C00]
1C22  e3 68                BR     [R68]
1C24  fa                   DI
1C25  a1 12 50 24          LD     R24, #5012
1C29  c3 51 5e 04 24       ST     [R50+45E], R24
1C2E  65 02 00 50          ADD    R50, #0002
1C32  61 3e 00 50          AND    R50, #003E
1C36  fb                   EI
1C37  20 8d                SJMP   1CC6
1C39  fa                   DI
1C3A  a1 9f a7 24          LD     R24, #A79F
1C3E  c3 57 9e 04 24       ST     [R56+49E], R24
1C43  65 02 00 56          ADD    R56, #0002
1C47  61 3e 00 56          AND    R56, #003E
1C4B  fb                   EI
1C4C  fa                   DI
1C4D  a1 36 8a 24          LD     R24, #8A36
1C51  c3 57 9e 04 24       ST     [R56+49E], R24
1C56  65 02 00 56          ADD    R56, #0002
1C5A  61 3e 00 56          AND    R56, #003E
1C5E  fb                   EI
1C5F  20 65                SJMP   1CC6
1C61  fa                   DI
1C62  a1 06 b1 24          LD     R24, #B106
1C66  c3 57 9e 04 24       ST     [R56+49E], R24
1C6B  65 02 00 56          ADD    R56, #0002
1C6F  61 3e 00 56          AND    R56, #003E
1C73  fb                   EI
1C74  fa                   DI
1C75  a1 26 8d 24          LD     R24, #8D26
1C79  c3 57 9e 04 24       ST     [R56+49E], R24
1C7E  65 02 00 56          ADD    R56, #0002
1C82  61 3e 00 56          AND    R56, #003E
1C86  fb                   EI
1C87  fa                   DI
1C88  a1 60 bb 24          LD     R24, #BB60
1C8C  c3 57 9e 04 24       ST     [R56+49E], R24
1C91  65 02 00 56          ADD    R56, #0002
1C95  61 3e 00 56          AND    R56, #003E
1C99  fb                   EI
1C9A  20 2a                SJMP   1CC6
1C9C  fa                   DI
1C9D  a1 0c 71 24          LD     R24, #710C
1CA1  c3 57 9e 04 24       ST     [R56+49E], R24
1CA6  65 02 00 56          ADD    R56, #0002
1CAA  61 3e 00 56          AND    R56, #003E
1CAE  fb                   EI
1CAF  fa                   DI
1CB0  a1 a0 73 24          LD     R24, #73A0
1CB4  c3 57 9e 04 24       ST     [R56+49E], R24
1CB9  65 02 00 56          ADD    R56, #0002
1CBD  61 3e 00 56          AND    R56, #003E
1CC1  fb                   EI
1CC2  20 02                SJMP   1CC6
1CC4  20 00                SJMP   1CC6
1CC6  3b 02 fd             JBS    R02.3, 1CC6
; Save ADC result to 050E + twice the channel
1CC9  c3 77 0e 05 02       ST     [R76+50E], R02
1CCE  fb                   EI
1CCF  f0                   RET

; Enrichment lookup. D816 or D7D0, scaled by a coolant weight.
1F72  3d bb 40             JBS    RBB.5, 1FB5
1F75  b0 9d 68             LDB    R68, R9D
1F78  a3 01 34 06 6e       LD     R6E, [0634]
1F7D  69 02 00 6e          SUB    R6E, #0002
1F81  ef fc 33             LCALL  5380
1F84  b0 a1 68             LDB    R68, RA1
1F87  a3 01 34 06 6e       LD     R6E, [0634]
1F8C  69 04 00 6e          SUB    R6E, #0004
1F90  ef 26 34             LCALL  53B9
1F93  a3 01 34 06 6e       LD     R6E, [0634]
1F98  ef b6 35             LCALL  5551
1F9B  5f 01 8e 03 6c 6c    MULUB  R6C, R6C, [038E]
1FA1  08 03 6c             SHR    R6C, #03
1FA4  c3 01 8c 03 6c       ST     [038C], R6C
1FA9  9b 01 8e 03 00       CMPB   R00, [038E]
1FAE  d7 44                JNE    1FF4
1FB0  71 df b8             ANDB   RB8, #DF
1FB3  20 3f                SJMP   1FF4
1FB5  b0 9d 68             LDB    R68, R9D
1FB8  a3 01 2c 06 6e       LD     R6E, [062C]
1FBD  69 02 00 6e          SUB    R6E, #0002
1FC1  ef bc 33             LCALL  5380
1FC4  b0 a1 68             LDB    R68, RA1
1FC7  a3 01 2c 06 6e       LD     R6E, [062C]
1FCC  69 04 00 6e          SUB    R6E, #0004
1FD0  ef e6 33             LCALL  53B9
1FD3  a3 01 2c 06 6e       LD     R6E, [062C]
1FD8  ef 76 35             LCALL  5551
1FDB  3b b8 08             JBS    RB8.3, 1FE6
1FDE  5f 01 8f 03 6c 6c    MULUB  R6C, R6C, [038F]
1FE4  20 06                SJMP   1FEC
1FE6  5f 01 90 03 6c 6c    MULUB  R6C, R6C, [0390]
1FEC  08 03 6c             SHR    R6C, #03
1FEF  c3 01 8c 03 6c       ST     [038C], R6C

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

; Transient amplitude from D756 and D76A
2AB4  b0 9d 68             LDB    R68, R9D
2AB7  a3 01 20 06 6e       LD     R6E, [0620]
2ABC  69 02 00 6e          SUB    R6E, #0002
2AC0  ef bd 28             LCALL  5380
2AC3  b0 a1 68             LDB    R68, RA1
2AC6  a3 01 20 06 6e       LD     R6E, [0620]
2ACB  69 04 00 6e          SUB    R6E, #0004
2ACF  ef e7 28             LCALL  53B9
2AD2  a3 01 20 06 6e       LD     R6E, [0620]
2AD7  ef 77 2a             LCALL  5551
2ADA  ac 6c 74             LDBZE  R74, R6C
2ADD  b3 01 d1 02 68       LDB    R68, [02D1]
2AE2  a3 01 22 06 6e       LD     R6E, [0622]
2AE7  69 02 00 6e          SUB    R6E, #0002
2AEB  ef 92 28             LCALL  5380
2AEE  b3 01 3e 02 68       LDB    R68, [023E]
2AF3  a3 01 22 06 6e       LD     R6E, [0622]
2AF8  69 04 00 6e          SUB    R6E, #0004
2AFC  ef ba 28             LCALL  53B9
2AFF  a3 01 22 06 6e       LD     R6E, [0622]
2B04  ef 4a 2a             LCALL  5551
2B07  5c 6c 74 74          MULUB  R74, R74, R6C
2B0B  8b 01 9c 03 74       CMP    R74, [039C]
2B10  d1 3d                JNH    2B4F
; Replace amplitude when larger and load duration from D8C4
2B12  c3 01 9c 03 74       ST     [039C], R74
2B17  b0 75 68             LDB    R68, R75
2B1A  a3 01 4c 06 6e       LD     R6E, [064C]
2B1F  69 02 00 6e          SUB    R6E, #0002
2B23  ef 4d 29             LCALL  5473
2B26  b3 01 3e 02 68       LDB    R68, [023E]
2B2B  a3 01 4c 06 6e       LD     R6E, [064C]
2B30  69 04 00 6e          SUB    R6E, #0004
2B34  ef 56 29             LCALL  548D
2B37  a3 01 4c 06 6e       LD     R6E, [064C]
2B3C  ef b4 2a             LCALL  55F3
2B3F  c3 01 98 03 6c       ST     [0398], R6C
2B44  05 6c                DEC    R6C
2B46  db 02                JC     2B4A
2B48  01 6c                CLR    R6C
2B4A  c3 01 9a 03 6c       ST     [039A], R6C
2B4F  01 68                CLR    R68
2B51  a3 01 9a 03 6a       LD     R6A, [039A]
; Remaining fraction into D7B2, then consume D8BC
2B56  8f 01 98 03 68       DIVU   R68, [0398]
2B5B  b0 69 68             LDB    R68, R69
2B5E  a3 01 28 06 6e       LD     R6E, [0628]
2B63  69 02 00 6e          SUB    R6E, #0002
2B67  ef 16 28             LCALL  5380
2B6A  a3 01 28 06 6e       LD     R6E, [0628]
2B6F  ef b4 29             LCALL  5526
2B72  a3 01 9c 03 68       LD     R68, [039C]
2B77  4c 6c 68 68          MULU   R68, R68, R6C
2B7B  0c 01 68             SHRL   R68, #01
2B7E  c7 01 97 03 6a       STB    [0397], R6A
2B83  c7 01 96 03 69       STB    [0396], R69
2B88  b0 9d 68             LDB    R68, R9D
2B8B  a3 01 4a 06 6e       LD     R6E, [064A]
2B90  69 02 00 6e          SUB    R6E, #0002
2B94  ef dc 28             LCALL  5473
2B97  a3 01 4a 06 6e       LD     R6E, [064A]
2B9C  ef 2c 2a             LCALL  55CB
2B9F  33 b6 03             JBC    RB6.3, 2BA5
2BA2  09 01 6c             SHL    R6C, #01
2BA5  a3 01 9a 03 68       LD     R68, [039A]
2BAA  68 6c 68             SUB    R68, R6C
2BAD  db 02                JC     2BB1
2BAF  01 68                CLR    R68
2BB1  88 00 68             CMP    R68, R00
2BB4  d7 03                JNE    2BB9
2BB6  71 bf c0             ANDB   RC0, #BF
2BB9  c3 01 9a 03 68       ST     [039A], R68
2BBE  e7 d1 7a             LJMP   A692

2F93  b3 01 50 0c 44       LDB    R44, [0C50]
2F98  36 44 04             JBC    R44.6, 2F9F
2F9B  01 40                CLR    R40
2F9D  20 08                SJMP   2FA7
; Coolant code indexes the 256-word timing table at 2BC2
2F9F  af 01 3e 02 40       LDBZE  R40, [023E]
2FA4  64 40 40             ADD    R40, R40
2FA7  a3 41 c2 2b 40       LD     R40, [R40+2BC2]
2FAC  b1 00 06             LDB    R06, #00
2FAF  44 40 92 04          ADD    R04, R92, R40
2FB3  fd                   NOP
2FB4  fd                   NOP
2FB5  fd                   NOP
2FB6  fd                   NOP
2FB7  fd                   NOP
2FB8  b1 30 06             LDB    R06, #30
; Advance the output reference by 3750 timer counts
2FBB  65 a6 0e 92          ADD    R92, #0EA6
2FBF  d3 03                JNC    2FC4
2FC1  91 02 c3             ORB    RC3, #02
2FC4  a0 92 04             LD     R04, R92
2FC7  f5                   POPA
2FC8  f0                   RET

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

340D  b0 68 74             LDB    R74, R68
3410  37 b8 03             JBC    RB8.7, 3416
3413  e7 7c 03             LJMP   3792
; Nonzero combined request takes the 3792 exit
3416  9b 01 b9 03 00       CMPB   R00, [03B9]
341B  df 03                JE     3420
341D  e7 72 03             LJMP   3792
3420  b3 01 82 0c 68       LDB    R68, [0C82]
3425  36 68 03             JBC    R68.6, 342B
3428  e7 47 03             LJMP   3772
342B  b3 01 3e 02 68       LDB    R68, [023E]
; Ignition diagnostic gate requires raw coolant below CEF8
3430  9b 85 b2 00 68       CMPB   R68, [R84+B2]
3435  d3 03                JNC    343A
3437  e7 38 03             LJMP   3772
343A  98 00 74             CMPB   R74, R00
343D  d7 02                JNE    3441
343F  20 6a                SJMP   34AB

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
; First injection request word to diagnostic packet
47ED  a3 01 1e 02 68       LD     R68, [021E]
47F2  c6 6b 68             STB    [R6A]+, R68
47F5  c6 6b 69             STB    [R6A]+, R69
47F8  b3 01 40 02 68       LDB    R68, [0240]
47FD  c6 6b 68             STB    [R6A]+, R68
4800  b3 01 a7 02 68       LDB    R68, [02A7]
4805  c6 6b 68             STB    [R6A]+, R68
4808  b3 01 6e 02 68       LDB    R68, [026E]
480D  c6 6b 68             STB    [R6A]+, R68
4810  b3 01 3f 02 68       LDB    R68, [023F]
4815  c6 6b 68             STB    [R6A]+, R68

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

4F51  37 4b 2f             JBC    R4B.7, 4F83
4F54  fa                   DI
4F55  b1 1e 0a             LDB    R0A, #1E
4F58  b1 e1 0a             LDB    R0A, #E1
; Separate direct stage 6 writer outside B0A7
4F5B  b1 06 68             LDB    R68, #06
4F5E  c7 01 d3 01 68       STB    [01D3], R68
4F63  3e 10 02             JBS    R10.6, 4F68
4F66  27 f6                SJMP   4F5E
4F68  71 f7 c8             ANDB   RC8, #F7
4F6B  c4 0f c8             STB    R0F, RC8
4F6E  b0 15 6a             LDB    R6A, R15
4F71  91 08 6a             ORB    R6A, #08

; Throttle ADC high byte from 050F
5012  b3 01 0f 05 69       LDB    R69, [050F]
5017  11 6e                CLRB   R6E
5019  b3 01 46 0c 6a       LDB    R6A, [0C46]
501E  9b 85 11 00 69       CMPB   R69, [R84+11]
5023  d9 33                JH     5058
5025  9b 85 13 00 69       CMPB   R69, [R84+13]
502A  d3 31                JNC    505D
502C  3e 6a 31             JBS    R6A.6, 5060
502F  58 32 69 6c          SUBB   R6C, R69, R32
5033  db 02                JC     5037
5035  13 6c                NEGB   R6C
5037  9b 85 0f 00 6c       CMPB   R6C, [R84+0F]
503C  d3 22                JNC    5060
503E  3b c6 0f             JBS    RC6.3, 5050
5041  9b 85 0d 00 6c       CMPB   R6C, [R84+0D]
5046  d3 0b                JNC    5053
5048  91 08 c6             ORB    RC6, #08
504B  b1 04 6e             LDB    R6E, #04
504E  20 10                SJMP   5060
5050  71 f7 c6             ANDB   RC6, #F7
5053  c4 32 69             STB    R32, R69
5056  20 08                SJMP   5060

; R33 = max(0, R32 - byte[0C37])
528D  5b 01 37 0c 32 33    SUBB   R33, R32, [0C37]
5293  db 02                JC     5297
5295  11 33                CLRB   R33
5297  b0 c2 74             LDB    R74, RC2
529A  11 c2                CLRB   RC2
529C  71 df c0             ANDB   RC0, #DF
529F  9b 85 10 00 33       CMPB   R33, [R84+10]
52A4  d3 30                JNC    52D6
52A6  91 02 c2             ORB    RC2, #02
52A9  b0 9d 68             LDB    R68, R9D
52AC  a3 01 0a 06 6e       LD     R6E, [060A]
52B1  69 02 00 6e          SUB    R6E, #0002
52B5  ef bb 01             LCALL  5473
52B8  a3 01 0a 06 6e       LD     R6E, [060A]
52BD  ef 0b 03             LCALL  55CB
52C0  c7 01 a8 02 6c       STB    [02A8], R6C
; Set RC2.2 at or above D4EA speed step
52C5  98 6c 33             CMPB   R33, R6C
52C8  d3 0c                JNC    52D6
52CA  91 04 c2             ORB    RC2, #04
52CD  3a 74 06             JBS    R74.2, 52D6
52D0  3b 31 03             JBS    R31.3, 52D6
52D3  91 04 31             ORB    R31, #04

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
548D  a2 6e 6e             LD     R6E, [R6E]
5490  ae 6f 6c             LDBZE  R6C, [R6E]+
5493  b0 6c 83             LDB    R83, R6C
5496  64 6c 6e             ADD    R6E, R6C
5499  b0 83 81             LDB    R81, R83
549C  05 6e                DEC    R6E
549E  9a 6e 68             CMPB   R68, [R6E]
54A1  db 04                JC     54A7
54A3  e0 81 f6             DJNZ   R81, 549C
54A6  f0                   RET
54A7  15 81                DECB   R81
54A9  f0                   RET
54AA  a2 6e 6e             LD     R6E, [R6E]
54AD  a2 6f 6c             LD     R6C, [R6E]+
54B0  b0 6c 6a             LDB    R6A, R6C
54B3  19 01 6c             SHLB   R6C, #01
54B6  64 6c 6e             ADD    R6E, R6C
54B9  b0 6a 80             LDB    R80, R6A
54BC  69 02 00 6e          SUB    R6E, #0002
54C0  8a 6e 68             CMP    R68, [R6E]
54C3  db 04                JC     54C9
54C5  e0 80 f4             DJNZ   R80, 54BC
54C8  f0                   RET
54C9  15 80                DECB   R80
54CB  f0                   RET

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
55D5  ac 80 6a             LDBZE  R6A, R80
55D8  19 01 6a             SHLB   R6A, #01
55DB  64 6e 6a             ADD    R6A, R6E
55DE  a2 6a 6c             LD     R6C, [R6A]
55E1  f0                   RET
55E2  5c 80 83 6a          MULUB  R6A, R83, R80
55E6  ac 81 68             LDBZE  R68, R81
55E9  64 68 6a             ADD    R6A, R68
55EC  64 6e 6a             ADD    R6A, R6E
55EF  ae 6a 6c             LDBZE  R6C, [R6A]
55F2  f0                   RET
55F3  5c 80 83 6a          MULUB  R6A, R83, R80
55F7  ac 81 68             LDBZE  R68, R81
55FA  64 68 6a             ADD    R6A, R68
55FD  09 01 6a             SHL    R6A, #01
5600  64 6e 6a             ADD    R6A, R6E
5603  a2 6a 6c             LD     R6C, [R6A]
5606  f0                   RET
5607  89 00 01 76          CMP    R76, #0100
560B  d3 06                JNC    5613
560D  89 ff 01 76          CMP    R76, #01FF

5724  98 6b 68             CMPB   R68, R6B
5727  d3 0a                JNC    5733
5729  78 6b 68             SUBB   R68, R6B
572C  7c 6c 68             MULUB  R68, R6C
572F  64 68 6a             ADD    R6A, R68
5732  f0                   RET
5733  58 68 6b 68          SUBB   R68, R6B, R68
5737  7c 6c 68             MULUB  R68, R6C
573A  68 68 6a             SUB    R6A, R68
573D  f0                   RET
573E  3f 69 0e             JBS    R69.7, 574F
5741  3f 6b 18             JBS    R6B.7, 575C
5744  64 6a 68             ADD    R68, R6A
5747  37 69 04             JBC    R69.7, 574E
574A  a1 ff 7f 68          LD     R68, #7FFF
574E  f0                   RET
574F  37 6b 0a             JBC    R6B.7, 575C
5752  64 6a 68             ADD    R68, R6A
5755  3f 69 f6             JBS    R69.7, 574E
5758  a0 1a 68             LD     R68, R1A
575B  f0                   RET
575C  64 6a 68             ADD    R68, R6A
575F  f0                   RET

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
; Decrement overrun ramp 02E8 using D8FE
5888  b0 9d 68             LDB    R68, R9D
588B  a3 01 50 06 6e       LD     R6E, [0650]
5890  69 02 00 6e          SUB    R6E, #0002
5894  ef dc fb             LCALL  5473
5897  a3 01 50 06 6e       LD     R6E, [0650]
589C  2d 37                SCALL  55D5
589E  33 b6 09             JBC    RB6.3, 58AA
58A1  64 6c 6c             ADD    R6C, R6C
58A4  d3 04                JNC    58AA
58A6  a1 ff 7f 6c          LD     R6C, #7FFF
58AA  a3 01 e8 02 74       LD     R74, [02E8]
58AF  68 6c 74             SUB    R74, R6C
58B2  db 02                JC     58B6
58B4  01 74                CLR    R74
58B6  f0                   RET

; D6B6 or D6DE using pulse word 029E and speed
59C3  b0 9d 68             LDB    R68, R9D
59C6  a3 01 16 06 6e       LD     R6E, [0616]
59CB  69 02 00 6e          SUB    R6E, #0002
59CF  ef ae f9             LCALL  5380
59D2  a3 01 9e 02 68       LD     R68, [029E]
59D7  a3 01 16 06 6e       LD     R6E, [0616]
59DC  69 04 00 6e          SUB    R6E, #0004
59E0  ef 51 fa             LCALL  5434
59E3  b3 01 fa 0c 68       LDB    R68, [0CFA]
59E8  3e 68 03             JBS    R68.6, 59EE
59EB  3a c9 0a             JBS    RC9.2, 59F8
59EE  a3 01 16 06 6e       LD     R6E, [0616]
59F3  ef 5b fb             LCALL  5551
59F6  20 08                SJMP   5A00
59F8  a3 01 14 06 6e       LD     R6E, [0614]
59FD  ef 51 fb             LCALL  5551
5A00  b3 89 00 00 68       LDB    R68, [R88+00]
5A05  b3 01 10 03 6a       LDB    R6A, [0310]
5A0A  3f 68 0e             JBS    R68.7, 5A1B
5A0D  3f 6a 19             JBS    R6A.7, 5A29
5A10  74 6a 68             ADDB   R68, R6A
5A13  37 68 16             JBC    R68.7, 5A2C
5A16  b1 7f 68             LDB    R68, #7F
5A19  20 11                SJMP   5A2C
5A1B  37 6a 0b             JBC    R6A.7, 5A29
5A1E  74 6a 68             ADDB   R68, R6A
5A21  3f 68 08             JBS    R68.7, 5A2C
5A24  b0 1b 68             LDB    R68, R1B
5A27  20 03                SJMP   5A2C
5A29  64 6a 68             ADD    R68, R6A
5A2C  3f 68 0d             JBS    R68.7, 5A3C
5A2F  74 6c 68             ADDB   R68, R6C
5A32  99 77 68             CMPB   R68, #77
5A35  d1 0c                JNH    5A43
5A37  b1 77 68             LDB    R68, #77
5A3A  20 07                SJMP   5A43
5A3C  74 6c 68             ADDB   R68, R6C
5A3F  db 02                JC     5A43
5A41  11 68                CLRB   R68
5A43  c7 01 84 02 68       STB    [0284], R68
5A48  b0 68 68             LDB    R68, R68
5A4B  c7 01 af 01 68       STB    [01AF], R68
5A50  36 10 f8             JBC    R10.6, 5A4B
5A53  f0                   RET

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

; Read sensor sample from 0139 + slot into 026F + slot
5B31  99 07 99             CMPB   R99, #07
5B34  df 15                JE     5B4B
5B36  ac 99 6a             LDBZE  R6A, R99
5B39  af 6b 54 5a 6c       LDBZE  R6C, [R6A+5A54]
5B3E  b3 6d 39 01 68       LDB    R68, [R6C+139]
5B43  36 10 f8             JBC    R10.6, 5B3E
5B46  c7 6d 6f 02 68       STB    [R6C+26F], R68
5B4B  44 6a 6a 68          ADD    R68, R6A, R6A
5B4F  a0 68 76             LD     R76, R68
5B52  33 b6 05             JBC    RB6.3, 5B5A
5B55  36 b6 02             JBC    RB6.6, 5B5A
5B58  20 a7                SJMP   5C01
; Estimated RPM/s to 02B8 from same-slot RPM delta times current RPM / 120
5B5A  4b 69 aa 02 9a 6a    SUB    R6A, R9A, [R68+2AA]
5B60  fe 4c 9a 6a 6c       MUL    R6C, R6A, R9A
5B65  fe 8d 78 00 6c       DIV    R6C, #0078
5B6A  c3 01 b8 02 6c       ST     [02B8], R6C
5B6F  69 06 00 68          SUB    R68, #0006
5B73  db 04                JC     5B79
5B75  65 0c 00 68          ADD    R68, #000C
5B79  4b 69 aa 02 9a 6a    SUB    R6A, R9A, [R68+2AA]
5B7F  fe 4c 9a 6a 6c       MUL    R6C, R6A, R9A
5B84  fe 8d 3c 00 6c       DIV    R6C, #003C
5B89  c3 01 b6 02 6c       ST     [02B6], R6C
5B8E  80 9a 9a             OR     R9A, R9A
5B91  d7 02                JNE    5B95
5B93  20 6c                SJMP   5C01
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
; Save current RPM in slot history for next change estimate
5C01  c3 77 aa 02 9a       ST     [R76+2AA], R9A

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

; Start from injection base 034C, skip ordinary corrections on RB8.7
5EE5  a3 01 4c 03 6e       LD     R6E, [034C]
5EEA  37 b8 03             JBC    RB8.7, 5EF0
5EED  e7 5e 03             LJMP   624E
5EF0  3d b4 06             JBS    RB4.5, 5EF9
5EF3  a0 9a 74             LD     R74, R9A
5EF6  ef 73 1d             LCALL  7C6C
; First multiplicative trim 0C24 followed by signed addition 026C
5EF9  a3 01 24 0c 68       LD     R68, [0C24]
5EFE  08 04 68             SHR    R68, #04
5F01  65 00 08 68          ADD    R68, #0800
5F05  4c 6e 68 6c          MULU   R6C, R68, R6E
5F09  0d 04 6c             SHLL   R6C, #04
5F0C  d3 04                JNC    5F12
5F0E  a1 ff ff 6e          LD     R6E, #FFFF
5F12  a3 01 6c 02 6a       LD     R6A, [026C]
5F17  3f 6b 0b             JBS    R6B.7, 5F25
5F1A  64 6a 6e             ADD    R6E, R6A
5F1D  d3 0d                JNC    5F2C
5F1F  a1 ff ff 6e          LD     R6E, #FFFF
5F23  20 07                SJMP   5F2C
5F25  64 6a 6e             ADD    R6E, R6A
5F28  db 02                JC     5F2C
5F2A  01 6e                CLR    R6E
; RA2 contribution to second Q12 multiplier
5F2C  a0 a2 68             LD     R68, RA2
5F2F  08 04 68             SHR    R68, #04
5F32  35 bb 07             JBC    RBB.5, 5F3C
5F35  67 01 92 03 68       ADD    R68, [0392]
5F3A  20 04                SJMP   5F40
5F3C  65 00 08 68          ADD    R68, #0800
; Combined request bypasses enrichment block, including full load
5F40  9b 01 b9 03 00       CMPB   R00, [03B9]
5F45  df 02                JE     5F49
5F47  21 82                SJMP   60CB
5F49  30 bc 02             JBC    RBC.0, 5F4E
5F4C  21 7d                SJMP   60CB
5F4E  9b 01 1a 07 00       CMPB   R00, [071A]
5F53  df 02                JE     5F57
5F55  21 74                SJMP   60CB
5F57  35 b4 03             JBC    RB4.5, 5F5D
5F5A  36 a4 0b             JBC    RA4.6, 5F68
5F5D  a3 01 68 03 6a       LD     R6A, [0368]
5F62  08 04 6a             SHR    R6A, #04
5F65  64 6a 68             ADD    R68, R6A
5F68  36 b8 05             JBC    RB8.6, 5F70
; Add post-start term 037E
5F6B  67 01 7e 03 68       ADD    R68, [037E]
5F70  35 b8 0e             JBC    RB8.5, 5F81
5F73  35 b4 06             JBC    RB4.5, 5F7C
5F76  3f a4 03             JBS    RA4.7, 5F7C
5F79  37 a5 05             JBC    RA5.7, 5F81
5F7C  67 01 8c 03 68       ADD    R68, [038C]
5F81  3a b8 02             JBS    RB8.2, 5F86
5F84  20 b3                SJMP   6039
5F86  37 b9 1b             JBC    RB9.7, 5FA4
5F89  a3 01 96 03 6a       LD     R6A, [0396]
5F8E  8b 01 94 03 6a       CMP    R6A, [0394]
5F93  d1 02                JNH    5F97
5F95  20 a7                SJMP   603E
5F97  71 bf c0             ANDB   RC0, #BF
5F9A  c3 01 96 03 00       ST     [0396], R00
5F9F  c3 01 9c 03 00       ST     [039C], R00
5FA4  35 b4 05             JBC    RB4.5, 5FAC
5FA7  3e a4 02             JBS    RA4.6, 5FAC
5FAA  20 7e                SJMP   602A
5FAC  a3 01 6a 03 6a       LD     R6A, [036A]
5FB1  08 04 6a             SHR    R6A, #04
5FB4  8b 01 94 03 6a       CMP    R6A, [0394]
5FB9  d3 4a                JNC    6005
5FBB  31 a6 31             JBC    RA6.1, 5FEF
5FBE  a3 01 68 03 6a       LD     R6A, [0368]
5FC3  08 04 6a             SHR    R6A, #04
5FC6  8b 01 94 03 6a       CMP    R6A, [0394]
5FCB  d3 02                JNC    5FCF
5FCD  21 18                SJMP   60E7
5FCF  a3 01 94 03 6c       LD     R6C, [0394]
5FD4  68 6a 6c             SUB    R6C, R6A
5FD7  db 02                JC     5FDB
5FD9  01 6c                CLR    R6C
5FDB  a3 01 94 03 6a       LD     R6A, [0394]
5FE0  09 04 6a             SHL    R6A, #04
5FE3  c3 01 68 03 6a       ST     [0368], R6A
5FE8  c3 01 94 03 6c       ST     [0394], R6C
5FED  20 3b                SJMP   602A
5FEF  3c a5 02             JBS    RA5.4, 5FF4
5FF2  20 f3                SJMP   60E7
5FF4  a3 01 68 03 6a       LD     R6A, [0368]
5FF9  08 04 6a             SHR    R6A, #04
5FFC  8b 01 94 03 6a       CMP    R6A, [0394]
6001  d3 02                JNC    6005
6003  20 e2                SJMP   60E7
6005  a3 01 68 03 6a       LD     R6A, [0368]
600A  08 04 6a             SHR    R6A, #04
600D  03 6a                NEG    R6A
600F  67 01 94 03 6a       ADD    R6A, [0394]
6014  71 bf a4             ANDB   RA4, #BF
6017  71 ef a5             ANDB   RA5, #EF
601A  71 fd a6             ANDB   RA6, #FD
601D  64 6a 68             ADD    R68, R6A
6020  db 02                JC     6024
6022  20 c3                SJMP   60E7
6024  a1 ff ff 68          LD     R68, #FFFF
6028  20 bd                SJMP   60E7
; Full-load term 0394
602A  67 01 94 03 68       ADD    R68, [0394]
602F  db 02                JC     6033
6031  20 b4                SJMP   60E7
6033  a1 ff ff 68          LD     R68, #FFFF
6037  20 ae                SJMP   60E7
6039  3f b9 02             JBS    RB9.7, 603E
603C  20 8d                SJMP   60CB
603E  35 b4 05             JBC    RB4.5, 6046
6041  3e a4 02             JBS    RA4.6, 6046
6044  20 78                SJMP   60BE
6046  a3 01 6a 03 6a       LD     R6A, [036A]
604B  08 04 6a             SHR    R6A, #04
604E  8b 01 96 03 6a       CMP    R6A, [0396]
6053  d3 46                JNC    609B
6055  31 a6 31             JBC    RA6.1, 6089
6058  a3 01 68 03 6a       LD     R6A, [0368]
605D  08 04 6a             SHR    R6A, #04
6060  8b 01 96 03 6a       CMP    R6A, [0396]
6065  d3 02                JNC    6069
6067  20 7e                SJMP   60E7
6069  a3 01 96 03 6c       LD     R6C, [0396]
606E  68 6a 6c             SUB    R6C, R6A
6071  db 02                JC     6075
6073  01 6c                CLR    R6C
6075  a3 01 96 03 6a       LD     R6A, [0396]
607A  09 04 6a             SHL    R6A, #04
607D  c3 01 68 03 6a       ST     [0368], R6A
6082  c3 01 96 03 6c       ST     [0396], R6C
6087  20 35                SJMP   60BE
6089  34 a5 5b             JBC    RA5.4, 60E7
608C  a3 01 68 03 6a       LD     R6A, [0368]
6091  08 04 6a             SHR    R6A, #04
6094  8b 01 96 03 6a       CMP    R6A, [0396]
6099  db 4c                JC     60E7
609B  a3 01 68 03 6a       LD     R6A, [0368]
60A0  08 04 6a             SHR    R6A, #04
60A3  03 6a                NEG    R6A
60A5  67 01 96 03 6a       ADD    R6A, [0396]
60AA  71 bf a4             ANDB   RA4, #BF
60AD  71 ef a5             ANDB   RA5, #EF
60B0  71 fd a6             ANDB   RA6, #FD
60B3  64 6a 68             ADD    R68, R6A
60B6  d3 2f                JNC    60E7
60B8  a1 ff ff 68          LD     R68, #FFFF
60BC  20 29                SJMP   60E7
; Transient term 0396
60BE  67 01 96 03 68       ADD    R68, [0396]
60C3  d3 22                JNC    60E7
60C5  a1 ff ff 68          LD     R68, #FFFF
60C9  20 1c                SJMP   60E7
60CB  36 b9 0b             JBC    RB9.6, 60D9
60CE  6b 01 9e 03 68       SUB    R68, [039E]
60D3  db 12                JC     60E7
60D5  01 68                CLR    R68
60D7  20 0e                SJMP   60E7
60D9  33 b8 0b             JBC    RB8.3, 60E7
60DC  a3 01 b2 03 6a       LD     R6A, [03B2]
60E1  09 04 6a             SHL    R6A, #04
60E4  64 6a 68             ADD    R68, R6A
60E7  4c 68 6e 6c          MULU   R6C, R6E, R68
60EB  0d 04 6c             SHLL   R6C, #04
60EE  d3 04                JNC    60F4
60F0  a1 ff ff 6e          LD     R6E, #FFFF
; Signed pulse correction 03AC
60F4  a3 01 ac 03 68       LD     R68, [03AC]
60F9  3f 69 0b             JBS    R69.7, 6107
60FC  64 68 6e             ADD    R6E, R68
60FF  d3 0d                JNC    610E
6101  a1 ff ff 6e          LD     R6E, #FFFF
6105  20 07                SJMP   610E
6107  64 68 6e             ADD    R6E, R68
610A  db 02                JC     610E
610C  01 6e                CLR    R6E
610E  30 bc 15             JBC    RBC.0, 6126
6111  af 85 9d 00 6a       LDBZE  R6A, [R84+9D]
6116  09 04 6a             SHL    R6A, #04
6119  4c 6a 6e 6c          MULU   R6C, R6E, R6A
611D  0d 04 6c             SHLL   R6C, #04
6120  d3 04                JNC    6126
6122  a1 ff ff 6e          LD     R6E, #FFFF
6126  36 b8 27             JBC    RB8.6, 6150
6129  33 ba 24             JBC    RBA.3, 6150
612C  8b 01 4a 03 6e       CMP    R6E, [034A]
6131  db 1a                JC     614D
6133  a3 01 4a 03 74       LD     R74, [034A]
6138  af 85 99 00 68       LDBZE  R68, [R84+99]
613D  09 03 68             SHL    R68, #03
6140  68 68 74             SUB    R74, R68
6143  88 74 6e             CMP    R6E, R74
6146  db 08                JC     6150
6148  a0 74 6e             LD     R6E, R74
614B  20 03                SJMP   6150
614D  71 f7 ba             ANDB   RBA, #F7
6150  37 b9 0d             JBC    RB9.7, 6160
6153  a0 6e 74             LD     R74, R6E
6156  4b 01 4a 03 6e 6c    SUB    R6C, R6E, [034A]
615C  d3 02                JNC    6160
615E  20 67                SJMP   61C7
6160  a0 00 6a             LD     R6A, R00
6163  b3 01 d9 01 68       LDB    R68, [01D9]
6168  36 10 f8             JBC    R10.6, 6163
616B  17 68                INCB   R68
616D  71 01 68             ANDB   R68, #01
6170  11 69                CLRB   R69
6172  64 68 68             ADD    R68, R68
6175  c7 69 da 01 6a       STB    [R68+1DA], R6A
617A  36 10 f8             JBC    R10.6, 6175
617D  c7 69 db 01 6b       STB    [R68+1DB], R6B
6182  36 10 f8             JBC    R10.6, 617D
6185  18 01 68             SHRB   R68, #01
6188  c7 01 d9 01 68       STB    [01D9], R68
618D  36 10 f8             JBC    R10.6, 6188
6190  a0 00 6a             LD     R6A, R00
6193  b3 01 d4 01 68       LDB    R68, [01D4]
6198  36 10 f8             JBC    R10.6, 6193
619B  17 68                INCB   R68
619D  71 01 68             ANDB   R68, #01
61A0  11 69                CLRB   R69
61A2  64 68 68             ADD    R68, R68
61A5  c7 69 d5 01 6a       STB    [R68+1D5], R6A
61AA  36 10 f8             JBC    R10.6, 61A5
61AD  c7 69 d6 01 6b       STB    [R68+1D6], R6B
61B2  36 10 f8             JBC    R10.6, 61AD
61B5  18 01 68             SHRB   R68, #01
61B8  c7 01 d4 01 68       STB    [01D4], R68
61BD  36 10 f8             JBC    R10.6, 61B8
61C0  c3 01 ea 04 00       ST     [04EA], R00
61C5  20 87                SJMP   624E
61C7  61 c0 ff 6c          AND    R6C, #FFC0
61CB  df 93                JE     6160
61CD  a0 6c 6a             LD     R6A, R6C
61D0  b3 01 d4 01 68       LDB    R68, [01D4]
61D5  36 10 f8             JBC    R10.6, 61D0
61D8  17 68                INCB   R68
61DA  71 01 68             ANDB   R68, #01
61DD  11 69                CLRB   R69
61DF  64 68 68             ADD    R68, R68
61E2  c7 69 d5 01 6a       STB    [R68+1D5], R6A
61E7  36 10 f8             JBC    R10.6, 61E2
61EA  c7 69 d6 01 6b       STB    [R68+1D6], R6B
61EF  36 10 f8             JBC    R10.6, 61EA
61F2  18 01 68             SHRB   R68, #01
61F5  c7 01 d4 01 68       STB    [01D4], R68
61FA  36 10 f8             JBC    R10.6, 61F5
61FD  c3 01 ea 04 6c       ST     [04EA], R6C
6202  6f 01 86 03 6c       MULU   R6C, [0386]
6207  0d 04 6c             SHLL   R6C, #04
620A  d3 04                JNC    6210
620C  a1 ff ff 6e          LD     R6E, #FFFF
6210  67 01 88 03 6e       ADD    R6E, [0388]
6215  d3 04                JNC    621B
6217  a1 ff ff 6e          LD     R6E, #FFFF
621B  a0 6e 6a             LD     R6A, R6E
621E  b3 01 d9 01 68       LDB    R68, [01D9]
6223  36 10 f8             JBC    R10.6, 621E
6226  17 68                INCB   R68
6228  71 01 68             ANDB   R68, #01
622B  11 69                CLRB   R69
622D  64 68 68             ADD    R68, R68
6230  c7 69 da 01 6a       STB    [R68+1DA], R6A
6235  36 10 f8             JBC    R10.6, 6230
6238  c7 69 db 01 6b       STB    [R68+1DB], R6B
623D  36 10 f8             JBC    R10.6, 6238
6240  18 01 68             SHRB   R68, #01
6243  c7 01 d9 01 68       STB    [01D9], R68
6248  36 10 f8             JBC    R10.6, 6243
624B  a0 74 6e             LD     R6E, R74
624E  c3 01 4a 03 6e       ST     [034A], R6E
6253  a3 01 4a 03 6e       LD     R6E, [034A]
; Per-slot difference to alternating buffers based at 01B5 + 5 * slot
6258  ac 99 68             LDBZE  R68, R99
625B  af 69 54 5a 6a       LDBZE  R6A, [R68+5A54]
6260  44 88 6a 76          ADD    R76, R6A, R88
6264  af 77 05 00 68       LDBZE  R68, [R76+05]
6269  09 04 68             SHL    R68, #04
626C  65 00 08 68          ADD    R68, #0800
6270  4c 6e 68 70          MULU   R70, R68, R6E
6274  0d 04 70             SHLL   R70, #04
6277  d3 04                JNC    627D
6279  a1 ff ff 72          LD     R72, #FFFF
627D  48 6e 72 70          SUB    R70, R72, R6E
6281  5d 05 6a 76          MULUB  R76, R6A, #05
6285  65 b5 01 76          ADD    R76, #01B5
6289  b2 76 68             LDB    R68, [R76]
628C  36 10 fa             JBC    R10.6, 6289
628F  17 68                INCB   R68
6291  71 01 68             ANDB   R68, #01
6294  11 69                CLRB   R69
6296  44 68 68 74          ADD    R74, R68, R68
629A  64 76 74             ADD    R74, R76
629D  07 74                INC    R74
629F  c6 74 70             STB    [R74], R70
62A2  36 10 fa             JBC    R10.6, 629F
62A5  07 74                INC    R74
62A7  c6 74 71             STB    [R74], R71
62AA  36 10 fa             JBC    R10.6, 62A7
62AD  c6 76 68             STB    [R76], R68
62B0  36 10 fa             JBC    R10.6, 62AD
; Apply global multiplier 0386 and minimum CE14
62B3  4f 01 86 03 6e 6c    MULU   R6C, R6E, [0386]
62B9  0d 04 6c             SHLL   R6C, #04
62BC  d3 04                JNC    62C2
62BE  a1 ff ff 6e          LD     R6E, #FFFF
62C2  8b 87 3c 00 6e       CMP    R6E, [R86+3C]
62C7  db 05                JC     62CE
62C9  a3 87 3c 00 6e       LD     R6E, [R86+3C]
62CE  44 6a 6a 76          ADD    R76, R6A, R6A
62D2  47 01 ea 04 6e 72    ADD    R72, R6E, [04EA]
62D8  d3 04                JNC    62DE
62DA  a1 ff ff 72          LD     R72, #FFFF
62DE  c3 77 ba 02 72       ST     [R76+2BA], R72
; Add voltage offset and queue alternating output at 01B1 or 01B3
62E3  67 01 88 03 6e       ADD    R6E, [0388]
62E8  d3 04                JNC    62EE
62EA  a1 ff ff 6e          LD     R6E, #FFFF
62EE  c3 77 1e 02 6e       ST     [R76+21E], R6E
62F3  a0 6e 6a             LD     R6A, R6E
62F6  b3 01 b0 01 68       LDB    R68, [01B0]
62FB  36 10 f8             JBC    R10.6, 62F6
62FE  17 68                INCB   R68
6300  71 01 68             ANDB   R68, #01
6303  11 69                CLRB   R69
6305  64 68 68             ADD    R68, R68
6308  c7 69 b1 01 6a       STB    [R68+1B1], R6A
630D  36 10 f8             JBC    R10.6, 6308
6310  c7 69 b2 01 6b       STB    [R68+1B2], R6B
6315  36 10 f8             JBC    R10.6, 6310
6318  18 01 68             SHRB   R68, #01
631B  c7 01 b0 01 68       STB    [01B0], R68
6320  36 10 f8             JBC    R10.6, 631B
6323  c3 01 9e 02 6e       ST     [029E], R6E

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
647C  c7 01 da 02 69       STB    [02DA], R69
6481  33 c1 36             JBC    RC1.3, 64BA
6484  71 f7 c1             ANDB   RC1, #F7
6487  9b 01 df 02 69       CMPB   R69, [02DF]
648C  d3 2c                JNC    64BA
648E  5b 01 df 02 69 6a    SUBB   R6A, R69, [02DF]
6494  b3 01 e9 02 6b       LDB    R6B, [02E9]
6499  58 6a 6b 6a          SUBB   R6A, R6B, R6A
649D  db 02                JC     64A1
649F  11 6a                CLRB   R6A
64A1  9b 01 0b 03 6a       CMPB   R6A, [030B]
64A6  db 08                JC     64B0
64A8  b3 01 0b 03 6a       LDB    R6A, [030B]
64AD  91 04 c0             ORB    RC0, #04
64B0  c7 01 e8 02 00       STB    [02E8], R00
64B5  c7 01 e9 02 6a       STB    [02E9], R6A
64BA  b3 01 da 02 69       LDB    R69, [02DA]
64BF  57 01 e9 02 1b 6a    ADDB   R6A, R1B, [02E9]
64C5  37 6a 09             JBC    R6A.7, 64D1
64C8  74 6a 69             ADDB   R69, R6A
64CB  db 0c                JC     64D9
64CD  11 69                CLRB   R69
64CF  20 08                SJMP   64D9
64D1  74 6a 69             ADDB   R69, R6A
64D4  d3 03                JNC    64D9
64D6  b1 ff 69             LDB    R69, #FF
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
6550  39 c1 02             JBS    RC1.1, 6555
6553  20 64                SJMP   65B9
6555  37 cb 05             JBC    RCB.7, 655D
6558  71 fd c1             ANDB   RC1, #FD
655B  21 2a                SJMP   6687
655D  33 b9 1c             JBC    RB9.3, 657C
6560  3b b8 03             JBS    RB8.3, 6566
6563  35 b9 20             JBC    RB9.5, 6586
6566  a3 01 b6 02 6a       LD     R6A, [02B6]
656B  37 6b 18             JBC    R6B.7, 6586
656E  8b 87 20 00 6a       CMP    R6A, [R86+20]
6573  db 11                JC     6586
6575  a3 01 ea 02 68       LD     R68, [02EA]
657A  21 0b                SJMP   6687
657C  3b b8 07             JBS    RB8.3, 6586
657F  36 c4 02             JBC    RC4.6, 6584
6582  20 c3                SJMP   6647
6584  20 61                SJMP   65E7
6586  11 68                CLRB   R68
6588  a3 01 d8 02 6a       LD     R6A, [02D8]
658D  88 68 6a             CMP    R6A, R68
6590  db 11                JC     65A3
6592  67 01 ec 02 6a       ADD    R6A, [02EC]
6597  db 1b                JC     65B4
6599  88 68 6a             CMP    R6A, R68
659C  db 16                JC     65B4
659E  a0 6a 68             LD     R68, R6A
65A1  20 e4                SJMP   6687
65A3  6b 01 ec 02 6a       SUB    R6A, [02EC]
65A8  d3 0a                JNC    65B4
65AA  88 68 6a             CMP    R6A, R68
65AD  d3 05                JNC    65B4
65AF  a0 6a 68             LD     R68, R6A
65B2  20 d3                SJMP   6687
65B4  71 fd c1             ANDB   RC1, #FD
65B7  20 ce                SJMP   6687
65B9  37 b8 02             JBC    RB8.7, 65BE
65BC  20 c9                SJMP   6687
65BE  33 b8 13             JBC    RB8.3, 65D4
65C1  37 cb 02             JBC    RCB.7, 65C6
65C4  20 c1                SJMP   6687
65C6  31 af 43             JBC    RAF.1, 660C
65C9  9b 01 8f 02 9c       CMPB   R9C, [028F]
65CE  d1 02                JNH    65D2
65D0  20 b5                SJMP   6687
65D2  20 38                SJMP   660C
65D4  36 c4 02             JBC    RC4.6, 65D9
65D7  20 6e                SJMP   6647
65D9  32 b9 02             JBC    RB9.2, 65DE
65DC  20 a9                SJMP   6687
65DE  51 3f c4 6c          ANDB   R6C, RC4, #3F
65E2  d7 03                JNE    65E7
65E4  35 c0 09             JBC    RC0.5, 65F0
65E7  9b 01 d9 02 69       CMPB   R69, [02D9]
65EC  d9 02                JH     65F0
65EE  20 97                SJMP   6687
65F0  9b 85 de 00 a1       CMPB   RA1, [R84+DE]
65F5  d3 07                JNC    65FE
65F7  af 85 d9 00 70       LDBZE  R70, [R84+D9]
65FC  20 13                SJMP   6611
65FE  9b 85 e2 00 9d       CMPB   R9D, [R84+E2]
6603  d3 07                JNC    660C
6605  af 85 d8 00 70       LDBZE  R70, [R84+D8]
660A  20 05                SJMP   6611
660C  af 85 d7 00 70       LDBZE  R70, [R84+D7]
6611  5b 01 d9 02 69 6a    SUBB   R6A, R69, [02D9]
6617  d3 17                JNC    6630
6619  98 70 6a             CMPB   R6A, R70
661C  db 02                JC     6620
661E  20 67                SJMP   6687
6620  b3 01 d9 02 6b       LDB    R6B, [02D9]
6625  54 70 6b 69          ADDB   R69, R6B, R70
6629  d3 5c                JNC    6687
662B  b1 ff 69             LDB    R69, #FF
662E  20 57                SJMP   6687
6630  13 6a                NEGB   R6A
6632  98 70 6a             CMPB   R6A, R70
6635  d3 50                JNC    6687
6637  b3 01 d9 02 6b       LDB    R6B, [02D9]
663C  58 70 6b 69          SUBB   R69, R6B, R70
6640  db 45                JC     6687
6642  b1 00 69             LDB    R69, #00
6645  20 40                SJMP   6687
6647  b3 01 f7 04 6c       LDB    R6C, [04F7]
664C  77 01 f1 02 6c       ADDB   R6C, [02F1]
6651  d3 03                JNC    6656
6653  b1 ff 6c             LDB    R6C, #FF
6656  5b 01 00 03 00 6e    SUBB   R6E, R00, [0300]
665C  54 6e 1b 6a          ADDB   R6A, R1B, R6E
6660  37 6a 09             JBC    R6A.7, 666C
6663  74 6a 6c             ADDB   R6C, R6A
6666  db 0c                JC     6674
6668  11 6c                CLRB   R6C
666A  20 08                SJMP   6674
666C  74 6a 6c             ADDB   R6C, R6A
666F  d3 03                JNC    6674
6671  b1 ff 6c             LDB    R6C, #FF
6674  98 6c 69             CMPB   R69, R6C
6677  d9 0b                JH     6684
6679  32 b5 0b             JBC    RB5.2, 6687
667C  71 bf c4             ANDB   RC4, #BF
667F  71 f8 b5             ANDB   RB5, #F8
6682  20 03                SJMP   6687
6684  b0 6c 69             LDB    R69, R6C
; Save limited result, complement upper byte for shared 012D
6687  c3 01 d8 02 68       ST     [02D8], R68
668C  12 69                NOTB   R69
668E  b0 69 68             LDB    R68, R69
6691  c7 01 2d 01 68       STB    [012D], R68
6696  36 10 f8             JBC    R10.6, 6691
; Slot trim from 02F2 plus static correction, bypass on RB8.7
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
; Store signed correction then export negated byte to 012E + slot
66D4  c7 6d 01 03 69       STB    [R6C+301], R69
66D9  13 69                NEGB   R69
66DB  b0 69 68             LDB    R68, R69
66DE  c7 6d 2e 01 68       STB    [R6C+12E], R68
66E3  36 10 f8             JBC    R10.6, 66DE
; Diagnostic uses current R99 rather than ahead index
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

; Limiter active and overrun each divert the enrichment path
67BF  30 bb 02             JBC    RBB.0, 67C4
67C2  20 98                SJMP   685C
67C4  33 c0 02             JBC    RC0.3, 67C9
67C7  20 93                SJMP   685C
67C9  28 be                SCALL  6889
67CB  3e a4 5a             JBS    RA4.6, 6828
67CE  9b 85 4e 00 a1       CMPB   RA1, [R84+4E]
67D3  d9 02                JH     67D7
67D5  20 8b                SJMP   6862
67D7  9b 85 61 00 9d       CMPB   R9D, [R84+61]
67DC  d9 02                JH     67E0
67DE  20 82                SJMP   6862
67E0  b3 01 6e 02 68       LDB    R68, [026E]
67E5  9b 85 87 00 68       CMPB   R68, [R84+87]
67EA  d9 0c                JH     67F8
67EC  b3 01 51 03 68       LDB    R68, [0351]
67F1  9b 85 ca 00 68       CMPB   R68, [R84+CA]
67F6  d9 0f                JH     6807
67F8  3a b8 0c             JBS    RB8.2, 6807
67FB  b3 01 a6 02 68       LDB    R68, [02A6]
6800  9b 85 e1 00 68       CMPB   R68, [R84+E1]
6805  db 5b                JC     6862
6807  91 40 a4             ORB    RA4, #40
680A  71 fb a6             ANDB   RA6, #FB
680D  91 02 a6             ORB    RA6, #02
6810  c3 01 68 03 00       ST     [0368], R00
6815  b1 0c 68             LDB    R68, #0C
6818  ef a3 57             LCALL  BFBE
681B  b1 0c 68             LDB    R68, #0C
681E  a3 87 44 00 6a       LD     R6A, [R86+44]
6823  ef b2 56             LCALL  BED8
6826  20 3a                SJMP   6862
6828  3c a5 37             JBS    RA5.4, 6862
682B  3a a6 26             JBS    RA6.2, 6854
682E  57 85 73 00 9d 68    ADDB   R68, R9D, [R84+73]
6834  d3 03                JNC    6839
6836  b1 ff 68             LDB    R68, #FF
6839  9b 85 61 00 68       CMPB   R68, [R84+61]
683E  d1 14                JNH    6854
6840  57 85 49 00 a1 68    ADDB   R68, RA1, [R84+49]
6846  d3 03                JNC    684B
6848  b1 ff 68             LDB    R68, #FF
684B  9b 85 4e 00 68       CMPB   R68, [R84+4E]
6850  d1 02                JNH    6854
6852  20 0e                SJMP   6862
6854  91 10 a5             ORB    RA5, #10
6857  71 fd a6             ANDB   RA6, #FD
685A  20 06                SJMP   6862
685C  71 bf a4             ANDB   RA4, #BF
685F  71 ef a5             ANDB   RA5, #EF
6862  e7 4c 3e             LJMP   A6B1
; Full-load or speed and load gates for DD1A
6865  3a b8 17             JBS    RB8.2, 687F
6868  9b 85 61 00 9d       CMPB   R9D, [R84+61]
686D  d1 07                JNH    6876
686F  9b 85 4e 00 a1       CMPB   RA1, [R84+4E]
6874  d9 09                JH     687F
6876  01 6c                CLR    R6C
6878  c3 01 6a 03 6c       ST     [036A], R6C
687D  20 02                SJMP   6881
687F  28 08                SCALL  6889
6881  c3 01 68 03 6c       ST     [0368], R6C
6886  e7 28 3e             LJMP   A6B1
; Combine 02EE, 02F0 and mean trim 0300 for DD1A
6889  b3 01 ee 02 6e       LDB    R6E, [02EE]
688E  77 01 f0 02 6e       ADDB   R6E, [02F0]
6893  d3 07                JNC    689C
6895  b3 01 00 03 6e       LDB    R6E, [0300]
689A  20 0a                SJMP   68A6
689C  77 01 00 03 6e       ADDB   R6E, [0300]
68A1  db 03                JC     68A6
68A3  b1 00 6e             LDB    R6E, #00
68A6  c7 01 a6 02 6e       STB    [02A6], R6E
68AB  b0 6e 68             LDB    R68, R6E
68AE  a3 01 b4 06 6e       LD     R6E, [06B4]
68B3  69 02 00 6e          SUB    R6E, #0002
68B7  ef c6 ea             LCALL  5380
68BA  a3 01 b4 06 6e       LD     R6E, [06B4]
68BF  ef 64 ec             LCALL  5526
68C2  b0 6c 6d             LDB    R6D, R6C
68C5  11 6c                CLRB   R6C
68C7  c3 01 6a 03 6c       ST     [036A], R6C
68CC  f0                   RET

; Knock processing. Cached grid or fresh held speed/load steps.
68E0  33 b6 14             JBC    RB6.3, 68F7
68E3  36 b6 11             JBC    RB6.6, 68F7
68E6  b3 01 bf 03 80       LDB    R80, [03BF]
68EB  b3 01 c0 03 81       LDB    R81, [03C0]
68F0  b3 01 c1 03 83       LDB    R83, [03C1]
68F5  20 5f                SJMP   6956
68F7  98 a9 9d             CMPB   R9D, RA9
68FA  db 06                JC     6902
68FC  58 9d a9 68          SUBB   R68, RA9, R9D
6900  20 04                SJMP   6906
6902  58 a9 9d 68          SUBB   R68, R9D, RA9
6906  9b 85 79 00 68       CMPB   R68, [R84+79]
690B  d3 03                JNC    6910
; RA9 follows R9D after the hysteresis test
690D  b0 9d a9             LDB    RA9, R9D
6910  98 aa a1             CMPB   RA1, RAA
6913  db 06                JC     691B
6915  58 a1 aa 68          SUBB   R68, RAA, RA1
6919  20 04                SJMP   691F
691B  58 aa a1 68          SUBB   R68, RA1, RAA
691F  9b 85 52 00 68       CMPB   R68, [R84+52]
6924  d3 03                JNC    6929
6926  b0 a1 aa             LDB    RAA, RA1
6929  b0 a9 68             LDB    R68, RA9
692C  a3 01 ca 06 6e       LD     R6E, [06CA]
6931  69 02 00 6e          SUB    R6E, #0002
6935  ef 3b eb             LCALL  5473
6938  b0 aa 68             LDB    R68, RAA
693B  a3 01 ca 06 6e       LD     R6E, [06CA]
6940  69 04 00 6e          SUB    R6E, #0004
6944  ef 46 eb             LCALL  548D
6947  c7 01 bf 03 80       STB    [03BF], R80
694C  c7 01 c0 03 81       STB    [03C0], R81
6951  c7 01 c1 03 83       STB    [03C1], R83
; Command pair for (R99 + 1) modulo six
6956  ac 99 72             LDBZE  R72, R99
6959  af 73 ce 68 76       LDBZE  R76, [R72+68CE]
695E  44 76 76 72          ADD    R72, R76, R76
6962  a3 73 6a 69 70       LD     R70, [R72+696A]
6967  e3 70                BR     [R70]

6976  a3 01 ca 06 6e       LD     R6E, [06CA]
697B  ef 64 ec             LCALL  55E2
697E  b0 6c 74             LDB    R74, R6C
6981  a3 01 d6 06 6e       LD     R6E, [06D6]
6986  ef 59 ec             LCALL  55E2
6989  b0 6c 75             LDB    R75, R6C
698C  20 76                SJMP   6A04
698E  a3 01 cc 06 6e       LD     R6E, [06CC]
6993  ef 4c ec             LCALL  55E2
6996  b0 6c 74             LDB    R74, R6C
6999  a3 01 d8 06 6e       LD     R6E, [06D8]
699E  ef 41 ec             LCALL  55E2
69A1  b0 6c 75             LDB    R75, R6C
69A4  20 5e                SJMP   6A04
69A6  a3 01 ce 06 6e       LD     R6E, [06CE]
69AB  ef 34 ec             LCALL  55E2
69AE  b0 6c 74             LDB    R74, R6C
69B1  a3 01 da 06 6e       LD     R6E, [06DA]
69B6  ef 29 ec             LCALL  55E2
69B9  b0 6c 75             LDB    R75, R6C
69BC  20 46                SJMP   6A04
69BE  a3 01 d0 06 6e       LD     R6E, [06D0]
69C3  ef 1c ec             LCALL  55E2
69C6  b0 6c 74             LDB    R74, R6C
69C9  a3 01 dc 06 6e       LD     R6E, [06DC]
69CE  ef 11 ec             LCALL  55E2
69D1  b0 6c 75             LDB    R75, R6C
69D4  20 2e                SJMP   6A04
69D6  a3 01 d2 06 6e       LD     R6E, [06D2]
69DB  ef 04 ec             LCALL  55E2
69DE  b0 6c 74             LDB    R74, R6C
69E1  a3 01 de 06 6e       LD     R6E, [06DE]
69E6  ef f9 eb             LCALL  55E2
69E9  b0 6c 75             LDB    R75, R6C
69EC  20 16                SJMP   6A04
69EE  a3 01 d4 06 6e       LD     R6E, [06D4]
69F3  ef ec eb             LCALL  55E2
69F6  b0 6c 74             LDB    R74, R6C
69F9  a3 01 e0 06 6e       LD     R6E, [06E0]
69FE  ef e1 eb             LCALL  55E2
6A01  b0 6c 75             LDB    R75, R6C
; Subtract upper nibble of 02F1, then send commands by parity
6A04  b3 01 f1 02 6c       LDB    R6C, [02F1]
6A09  08 04 6c             SHR    R6C, #04
6A0C  78 6c 74             SUBB   R74, R6C
6A0F  db 03                JC     6A14
6A11  b1 00 74             LDB    R74, #00
6A14  78 6c 75             SUBB   R75, R6C
6A17  db 03                JC     6A1C
6A19  b1 00 75             LDB    R75, #00
6A1C  01 6a                CLR    R6A
6A1E  30 76 04             JBC    R76.0, 6A25
6A21  a1 01 00 6a          LD     R6A, #0001
6A25  b0 74 68             LDB    R68, R74
6A28  c7 6b 35 01 68       STB    [R6A+135], R68
6A2D  36 10 f8             JBC    R10.6, 6A28
6A30  b0 75 68             LDB    R68, R75
6A33  c7 6b 37 01 68       STB    [R6A+137], R68
6A38  36 10 f8             JBC    R10.6, 6A33
6A3B  c3 73 c2 03 74       ST     [R72+3C2], R74
6A40  b3 01 fa 0c 6a       LDB    R6A, [0CFA]
6A45  73 01 7d 0c 6a       ANDB   R6A, [0C7D]
6A4A  36 6a 0d             JBC    R6A.6, 6A5A
; Paired fault selects 0740 floor directly for command slot
6A4D  a3 01 40 07 74       LD     R74, [0740]
6A52  c3 73 f2 02 74       ST     [R72+2F2], R74
6A57  e7 c2 05             LJMP   701C
; Refresh mean of six correction high bytes at phase zero
6A5A  98 00 99             CMPB   R99, R00
6A5D  d7 35                JNE    6A94
6A5F  af 01 f3 02 68       LDBZE  R68, [02F3]
6A64  af 01 f5 02 6a       LDBZE  R6A, [02F5]
6A69  64 6a 68             ADD    R68, R6A
6A6C  af 01 f7 02 6a       LDBZE  R6A, [02F7]
6A71  64 6a 68             ADD    R68, R6A
6A74  af 01 f9 02 6a       LDBZE  R6A, [02F9]
6A79  64 6a 68             ADD    R68, R6A
6A7C  af 01 fb 02 6a       LDBZE  R6A, [02FB]
6A81  64 6a 68             ADD    R68, R6A
6A84  af 01 fd 02 6a       LDBZE  R6A, [02FD]
6A89  64 6a 68             ADD    R68, R6A
6A8C  9d 06 68             DIVUB  R68, #06
6A8F  c7 01 00 03 68       STB    [0300], R68
6A94  51 81 b8 68          ANDB   R68, RB8, #81
6A98  df 03                JE     6A9D
6A9A  e7 7f 05             LJMP   701C
6A9D  ac 99 68             LDBZE  R68, R99
; Process sample slot (R99 + 3) modulo six
6AA0  af 69 54 5a 72       LDBZE  R72, [R68+5A54]
6AA5  44 72 72 76          ADD    R76, R72, R72
6AA9  a3 77 76 02 74       LD     R74, [R76+276]
6AAE  a3 77 b6 6a 68       LD     R68, [R76+6AB6]
6AB3  e3 68                BR     [R68]

6AC2  5d 03 80 6a          MULUB  R6A, R80, #03
6AC6  54 81 6a ae          ADDB   RAE, R6A, R81
6ACA  ac ae 68             LDBZE  R68, RAE
6ACD  45 00 0b 68 ac       ADD    RAC, R68, #0B00
6AD2  20 58                SJMP   6B2C
6AD4  5d 03 80 6a          MULUB  R6A, R80, #03
6AD8  54 81 6a ae          ADDB   RAE, R6A, R81
6ADC  ac ae 68             LDBZE  R68, RAE
6ADF  45 30 0b 68 ac       ADD    RAC, R68, #0B30
6AE4  20 46                SJMP   6B2C
6AE6  5d 03 80 6a          MULUB  R6A, R80, #03
6AEA  54 81 6a ae          ADDB   RAE, R6A, R81
6AEE  ac ae 68             LDBZE  R68, RAE
6AF1  45 60 0b 68 ac       ADD    RAC, R68, #0B60
6AF6  20 34                SJMP   6B2C
6AF8  5d 03 80 6a          MULUB  R6A, R80, #03
6AFC  54 81 6a ae          ADDB   RAE, R6A, R81
6B00  ac ae 68             LDBZE  R68, RAE
6B03  45 90 0b 68 ac       ADD    RAC, R68, #0B90
6B08  20 22                SJMP   6B2C
6B0A  5d 03 80 6a          MULUB  R6A, R80, #03
6B0E  54 81 6a ae          ADDB   RAE, R6A, R81
6B12  ac ae 68             LDBZE  R68, RAE
6B15  45 c0 0b 68 ac       ADD    RAC, R68, #0BC0
6B1A  20 10                SJMP   6B2C
6B1C  5d 03 80 6a          MULUB  R6A, R80, #03
6B20  54 81 6a ae          ADDB   RAE, R6A, R81
6B24  ac ae 68             LDBZE  R68, RAE
6B27  45 f0 0b 68 ac       ADD    RAC, R68, #0BF0
6B2C  98 00 cc             CMPB   RCC, R00
6B2F  df 02                JE     6B33
6B31  21 0b                SJMP   6C3E
; Floor the reference at CE71, test low signal above speed gate
6B33  9b 85 2b 00 75       CMPB   R75, [R84+2B]
6B38  db 0a                JC     6B44
6B3A  b1 02 6e             LDB    R6E, #02
6B3D  b3 85 2b 00 75       LDB    R75, [R84+2B]
6B42  20 02                SJMP   6B46
6B44  11 6e                CLRB   R6E
6B46  9b 85 60 00 9d       CMPB   R9D, [R84+60]
6B4B  db 02                JC     6B4F
6B4D  20 e4                SJMP   6C33
6B4F  39 76 5f             JBS    R76.1, 6BB1
6B52  b3 01 5a 0c 6a       LDB    R6A, [0C5A]
6B57  b3 01 03 07 6c       LDB    R6C, [0703]
6B5C  98 00 6e             CMPB   R6E, R00
6B5F  d7 13                JNE    6B74
6B61  98 00 6c             CMPB   R6C, R00
6B64  df 03                JE     6B69
6B66  e0 6c 3c             DJNZ   R6C, 6BA5
6B69  36 6a 3e             JBC    R6A.6, 6BAA
6B6C  71 bf 6a             ANDB   R6A, #BF
6B6F  91 80 6a             ORB    R6A, #80
6B72  20 31                SJMP   6BA5
6B74  3e 6a 38             JBS    R6A.6, 6BAF
6B77  36 6a 07             JBC    R6A.6, 6B81
6B7A  9b 85 26 00 6c       CMPB   R6C, [R84+26]
6B7F  db 2e                JC     6BAF
6B81  b3 01 9d 00 68       LDB    R68, [009D]
6B86  b3 01 13 05 69       LDB    R69, [0513]
6B8B  b3 85 25 00 70       LDB    R70, [R84+25]
6B90  b3 85 26 00 71       LDB    R71, [R84+26]
; Fault 64, sensor 1
6B95  b1 40 6b             LDB    R6B, #40
6B98  b1 00 6d             LDB    R6D, #00
6B9B  b1 04 6f             LDB    R6F, #04
6B9E  a1 59 0c 72          LD     R72, #0C59
6BA2  ef a4 ea             LCALL  5649
6BA5  c7 01 5a 0c 6a       STB    [0C5A], R6A
6BAA  c7 01 03 07 6c       STB    [0703], R6C
6BAF  20 5d                SJMP   6C0E
6BB1  b3 01 5f 0c 6a       LDB    R6A, [0C5F]
6BB6  b3 01 04 07 6c       LDB    R6C, [0704]
6BBB  98 00 6e             CMPB   R6E, R00
6BBE  d7 13                JNE    6BD3
6BC0  98 00 6c             CMPB   R6C, R00
6BC3  df 03                JE     6BC8
6BC5  e0 6c 3c             DJNZ   R6C, 6C04
6BC8  36 6a 3e             JBC    R6A.6, 6C09
6BCB  71 bf 6a             ANDB   R6A, #BF
6BCE  91 80 6a             ORB    R6A, #80
6BD1  20 31                SJMP   6C04
6BD3  3e 6a 38             JBS    R6A.6, 6C0E
6BD6  36 6a 07             JBC    R6A.6, 6BE0
6BD9  9b 85 26 00 6c       CMPB   R6C, [R84+26]
6BDE  db 2e                JC     6C0E
6BE0  b3 01 9d 00 68       LDB    R68, [009D]
6BE5  b3 01 13 05 69       LDB    R69, [0513]
6BEA  b3 85 25 00 70       LDB    R70, [R84+25]
6BEF  b3 85 26 00 71       LDB    R71, [R84+26]
; Fault 63, sensor 2
6BF4  b1 3f 6b             LDB    R6B, #3F
6BF7  b1 00 6d             LDB    R6D, #00
6BFA  b1 05 6f             LDB    R6F, #05
6BFD  a1 5e 0c 72          LD     R72, #0C5E
6C01  ef 45 ea             LCALL  5649
6C04  c7 01 5f 0c 6a       STB    [0C5F], R6A
6C09  c7 01 04 07 6c       STB    [0704], R6C
6C0E  b3 01 5a 0c 6a       LDB    R6A, [0C5A]
6C13  3e 6a 0d             JBS    R6A.6, 6C23
6C16  b3 01 5f 0c 6b       LDB    R6B, [0C5F]
6C1B  3e 6b 05             JBS    R6B.6, 6C23
6C1E  71 bf a8             ANDB   RA8, #BF
6C21  20 10                SJMP   6C33
6C23  91 40 a8             ORB    RA8, #40
6C26  b3 01 45 02 68       LDB    R68, [0245]
6C2B  71 f7 68             ANDB   R68, #F7
6C2E  c7 01 45 02 68       STB    [0245], R68
6C33  c7 01 ce 03 75       STB    [03CE], R75
6C38  a0 76 72             LD     R72, R76
6C3B  08 01 72             SHR    R72, #01
; E162 minimum held load for event detection
6C3E  a3 01 e2 06 6e       LD     R6E, [06E2]
6C43  ef 85 e9             LCALL  55CB
6C46  b3 01 ff 02 68       LDB    R68, [02FF]
6C4B  98 6c aa             CMPB   RAA, R6C
6C4E  db 02                JC     6C52
6C50  21 31                SJMP   6D83
6C52  39 a8 05             JBS    RA8.1, 6C5A
6C55  91 3f 68             ORB    R68, #3F
6C58  20 05                SJMP   6C5F
6C5A  73 73 da 68 68       ANDB   R68, [R72+68DA]
6C5F  c7 01 ff 02 68       STB    [02FF], R68
6C64  91 02 a8             ORB    RA8, #02
6C67  3b a8 02             JBS    RA8.3, 6C6C
6C6A  21 1a                SJMP   6D86
6C6C  b3 01 82 0c 6a       LDB    R6A, [0C82]
6C71  36 6a 02             JBC    R6A.6, 6C76
6C74  20 f0                SJMP   6D66
6C76  36 a8 02             JBC    RA8.6, 6C7B
6C79  20 eb                SJMP   6D66
6C7B  99 00 68             CMPB   R68, #00
6C7E  d7 0a                JNE    6C8A
6C80  b3 73 39 07 68       LDB    R68, [R72+739]
6C85  98 ae 68             CMPB   R68, RAE
6C88  df 47                JE     6CD1
6C8A  b3 85 23 00 68       LDB    R68, [R84+23]
6C8F  38 68 3f             JBS    R68.0, 6CD1
6C92  c7 73 39 07 ae       STB    [R72+739], RAE
; Reload learned cell, limited by CF1C, bypass event compare
6C97  b2 ac 6f             LDB    R6F, [RAC]
6C9A  11 6e                CLRB   R6E
6C9C  a3 77 4e 02 70       LD     R70, [R76+24E]
6CA1  88 70 6e             CMP    R6E, R70
6CA4  db 13                JC     6CB9
6CA6  48 6e 70 68          SUB    R68, R70, R6E
6CAA  9b 85 d6 00 69       CMPB   R69, [R84+D6]
6CAF  d3 19                JNC    6CCA
6CB1  5b 85 d6 00 71 6f    SUBB   R6F, R71, [R84+D6]
6CB7  20 11                SJMP   6CCA
6CB9  48 70 6e 68          SUB    R68, R6E, R70
6CBD  9b 85 d6 00 69       CMPB   R69, [R84+D6]
6CC2  d3 06                JNC    6CCA
6CC4  57 85 d6 00 71 6f    ADDB   R6F, R71, [R84+D6]
6CCA  b0 6f 71             LDB    R71, R6F
6CCD  11 70                CLRB   R70
6CCF  20 a4                SJMP   6D75
; Dispatch to one of six DDBC bank lookups
6CD1  a3 77 d8 6c 68       LD     R68, [R76+6CD8]
6CD6  e3 68                BR     [R68]

6CE4  a3 01 be 06 6e       LD     R6E, [06BE]
6CE9  ef f6 e8             LCALL  55E2
6CEC  20 30                SJMP   6D1E
6CEE  a3 01 c0 06 6e       LD     R6E, [06C0]
6CF3  ef ec e8             LCALL  55E2
6CF6  20 26                SJMP   6D1E
6CF8  a3 01 c2 06 6e       LD     R6E, [06C2]
6CFD  ef e2 e8             LCALL  55E2
6D00  20 1c                SJMP   6D1E
6D02  a3 01 c4 06 6e       LD     R6E, [06C4]
6D07  ef d8 e8             LCALL  55E2
6D0A  20 12                SJMP   6D1E
6D0C  a3 01 c6 06 6e       LD     R6E, [06C6]
6D11  ef ce e8             LCALL  55E2
6D14  20 08                SJMP   6D1E
6D16  a3 01 c8 06 6e       LD     R6E, [06C8]
6D1B  ef c4 e8             LCALL  55E2
; Threshold = factor byte * reference >> 5, optional CE68 scaling
6D1E  5f 01 ce 03 6c 68    MULUB  R68, R6C, [03CE]
6D24  08 05 68             SHR    R68, #05
6D27  b3 01 46 02 6a       LDB    R6A, [0246]
6D2C  31 6a 0c             JBC    R6A.1, 6D3B
6D2F  af 85 22 00 6c       LDBZE  R6C, [R84+22]
6D34  4c 6c 68 68          MULU   R68, R68, R6C
6D38  0c 05 68             SHRL   R68, #05
6D3B  af 73 6f 02 6a       LDBZE  R6A, [R72+26F]
; Sample at threshold sets event bit. Twice threshold selects CF21.
6D40  88 68 6a             CMP    R6A, R68
6D43  d3 62                JNC    6DA7
6D45  b3 01 45 02 6c       LDB    R6C, [0245]
6D4A  91 08 6c             ORB    R6C, #08
6D4D  c7 01 45 02 6c       STB    [0245], R6C
6D52  64 68 68             ADD    R68, R68
6D55  a3 77 4e 02 70       LD     R70, [R76+24E]
6D5A  88 68 6a             CMP    R6A, R68
6D5D  d3 11                JNC    6D70
6D5F  7b 85 db 00 71       SUBB   R71, [R84+DB]
6D64  20 0f                SJMP   6D75
6D66  a3 77 4e 02 70       LD     R70, [R76+24E]
6D6B  c7 01 20 0c 1b       STB    [0C20], R1B
; CF20 event or fallback step
6D70  7b 85 da 00 71       SUBB   R71, [R84+DA]
6D75  57 01 20 0c 1b 69    ADDB   R69, R1B, [0C20]
6D7B  11 68                CLRB   R68
6D7D  44 68 70 74          ADD    R74, R70, R68
6D81  20 74                SJMP   6DF7
6D83  71 fd a8             ANDB   RA8, #FD
6D86  51 c0 c4 68          ANDB   R68, RC4, #C0
6D8A  d7 48                JNE    6DD4
6D8C  a3 77 f2 02 74       LD     R74, [R76+2F2]
6D91  a3 77 4e 02 70       LD     R70, [R76+24E]
6D96  88 1a 74             CMP    R74, R1A
6D99  df 4f                JE     6DEA
; CF1F fast recovery below gate
6D9B  77 85 d9 00 75       ADDB   R75, [R84+D9]
6DA0  77 85 d9 00 71       ADDB   R71, [R84+D9]
6DA5  20 37                SJMP   6DDE
6DA7  51 c0 c4 68          ANDB   R68, RC4, #C0
6DAB  d7 27                JNE    6DD4
6DAD  a3 77 4e 02 70       LD     R70, [R76+24E]
6DB2  57 01 20 0c 1b 69    ADDB   R69, R1B, [0C20]
6DB8  54 71 69 75          ADDB   R75, R69, R71
6DBC  b0 70 74             LDB    R74, R70
6DBF  88 1a 74             CMP    R74, R1A
6DC2  df 26                JE     6DEA
; E196 fractional recovery on quiet eligible sample
6DC4  a3 01 e6 06 6e       LD     R6E, [06E6]
6DC9  ef 09 e8             LCALL  55D5
6DCC  64 6c 70             ADD    R70, R6C
6DCF  64 6c 74             ADD    R74, R6C
6DD2  20 0a                SJMP   6DDE
6DD4  a3 77 f2 02 74       LD     R74, [R76+2F2]
6DD9  a3 77 4e 02 70       LD     R70, [R76+24E]
6DDE  37 75 03             JBC    R75.7, 6DE4
6DE1  a0 1a 74             LD     R74, R1A
6DE4  37 71 03             JBC    R71.7, 6DEA
6DE7  a0 1a 70             LD     R70, R1A
6DEA  b3 01 45 02 68       LDB    R68, [0245]
6DEF  71 f7 68             ANDB   R68, #F7
6DF2  c7 01 45 02 68       STB    [0245], R68
; CF22 limits deviation from mean before DD98 floor
6DF7  5b 01 00 03 75 68    SUBB   R68, R75, [0300]
6DFD  db 18                JC     6E17
6DFF  13 68                NEGB   R68
6E01  9b 85 dc 00 68       CMPB   R68, [R84+DC]
6E06  d1 35                JNH    6E3D
6E08  b3 01 00 03 68       LDB    R68, [0300]
6E0D  5b 85 dc 00 68 75    SUBB   R75, R68, [R84+DC]
6E13  11 74                CLRB   R74
6E15  20 14                SJMP   6E2B
6E17  9b 85 dc 00 68       CMPB   R68, [R84+DC]
6E1C  d1 1f                JNH    6E3D
6E1E  b3 01 00 03 68       LDB    R68, [0300]
6E23  57 85 dc 00 68 75    ADDB   R75, R68, [R84+DC]
6E29  11 74                CLRB   R74
6E2B  57 01 20 0c 1b 68    ADDB   R68, R1B, [0C20]
6E31  58 68 75 71          SUBB   R71, R75, R68
6E35  11 70                CLRB   R70
6E37  37 71 03             JBC    R71.7, 6E3D
6E3A  b0 1b 71             LDB    R71, R1B
6E3D  8b 01 40 07 74       CMP    R74, [0740]
6E42  db 11                JC     6E55
6E44  a3 01 40 07 74       LD     R74, [0740]
6E49  57 01 20 0c 1b 69    ADDB   R69, R1B, [0C20]
6E4F  11 68                CLRB   R68
6E51  48 68 74 70          SUB    R70, R74, R68
6E55  88 1a 74             CMP    R74, R1A
6E58  df 07                JE     6E61
6E5A  93 73 d4 68 c4       ORB    RC4, [R72+68D4]
6E5F  20 05                SJMP   6E66
6E61  73 73 da 68 c4       ANDB   RC4, [R72+68DA]
; Save internal and effective corrections for this slot
6E66  c3 77 4e 02 70       ST     [R76+24E], R70
6E6B  c7 01 fe 02 71       STB    [02FE], R71
6E70  c3 77 f2 02 74       ST     [R76+2F2], R74
; Learning gates before write through RAC
6E75  3b b8 42             JBS    RB8.3, 6EBA
6E78  3f b8 3f             JBS    RB8.7, 6EBA
6E7B  3e c4 3c             JBS    RC4.6, 6EBA
6E7E  51 fb c5 68          ANDB   R68, RC5, #FB
6E82  d7 36                JNE    6EBA
6E84  b3 01 46 02 68       LDB    R68, [0246]
6E89  71 03 68             ANDB   R68, #03
6E8C  d7 2c                JNE    6EBA
6E8E  b3 01 7d 0c 68       LDB    R68, [0C7D]
6E93  3e 68 24             JBS    R68.6, 6EBA
6E96  b3 01 82 0c 68       LDB    R68, [0C82]
6E9B  3e 68 1c             JBS    R68.6, 6EBA
6E9E  32 a8 19             JBC    RA8.2, 6EBA
6EA1  31 a8 16             JBC    RA8.1, 6EBA
6EA4  33 a8 13             JBC    RA8.3, 6EBA
6EA7  3e a8 10             JBS    RA8.6, 6EBA
6EAA  91 01 a8             ORB    RA8, #01
6EAD  b3 85 23 00 68       LDB    R68, [R84+23]
6EB2  38 68 08             JBS    R68.0, 6EBD
6EB5  c6 ac 71             STB    [RAC], R71
6EB8  20 03                SJMP   6EBD
6EBA  71 fe a8             ANDB   RA8, #FE
; Filter channel reference with CE72 or CE73, cap at CE70
6EBD  98 00 cc             CMPB   RCC, R00
6EC0  df 02                JE     6EC4
6EC2  20 7d                SJMP   6F41
6EC4  a3 01 e4 06 6e       LD     R6E, [06E4]
6EC9  ef 09 e7             LCALL  55D5
6ECC  a3 01 b8 02 68       LD     R68, [02B8]
6ED1  b3 01 46 02 6a       LDB    R6A, [0246]
6ED6  37 69 02             JBC    R69.7, 6EDB
6ED9  03 68                NEG    R68
6EDB  88 6c 68             CMP    R68, R6C
6EDE  d3 0a                JNC    6EEA
6EE0  b3 85 2d 00 6c       LDB    R6C, [R84+2D]
6EE5  91 01 6a             ORB    R6A, #01
6EE8  20 08                SJMP   6EF2
6EEA  b3 85 2c 00 6c       LDB    R6C, [R84+2C]
6EEF  71 fe 6a             ANDB   R6A, #FE
6EF2  c7 01 46 02 6a       STB    [0246], R6A
6EF7  71 02 6a             ANDB   R6A, #02
6EFA  df 25                JE     6F21
6EFC  b3 01 07 03 6a       LDB    R6A, [0307]
6F01  99 00 6a             CMPB   R6A, #00
6F04  df 0e                JE     6F14
6F06  15 6a                DECB   R6A
6F08  c7 01 07 03 6a       STB    [0307], R6A
6F0D  b3 85 2d 00 6c       LDB    R6C, [R84+2D]
6F12  20 0d                SJMP   6F21
6F14  b3 01 46 02 6a       LDB    R6A, [0246]
6F19  71 fd 6a             ANDB   R6A, #FD
6F1C  c7 01 46 02 6a       STB    [0246], R6A
6F21  b3 73 6f 02 68       LDB    R68, [R72+26F]
6F26  a3 77 76 02 6a       LD     R6A, [R76+276]
6F2B  ef f6 e7             LCALL  5724
6F2E  9b 85 2a 00 6b       CMPB   R6B, [R84+2A]
6F33  d1 07                JNH    6F3C
6F35  b3 85 2a 00 6b       LDB    R6B, [R84+2A]
6F3A  11 6a                CLRB   R6A
6F3C  c3 77 76 02 6a       ST     [R76+276], R6A
6F41  99 01 99             CMPB   R99, #01
6F44  df 02                JE     6F48
6F46  20 d4                SJMP   701C
6F48  36 a8 02             JBC    RA8.6, 6F4D
6F4B  20 c7                SJMP   7014
6F4D  38 a8 02             JBS    RA8.0, 6F52
6F50  20 ca                SJMP   701C
6F52  3c a8 02             JBS    RA8.4, 6F57
6F55  20 c5                SJMP   701C
6F57  af 01 4f 02 68       LDBZE  R68, [024F]
6F5C  af 01 51 02 6a       LDBZE  R6A, [0251]
6F61  64 6a 68             ADD    R68, R6A
6F64  af 01 53 02 6a       LDBZE  R6A, [0253]
6F69  64 6a 68             ADD    R68, R6A
6F6C  af 01 55 02 6a       LDBZE  R6A, [0255]
6F71  64 6a 68             ADD    R68, R6A
6F74  af 01 57 02 6a       LDBZE  R6A, [0257]
6F79  64 6a 68             ADD    R68, R6A
6F7C  af 01 59 02 6a       LDBZE  R6A, [0259]
6F81  64 6a 68             ADD    R68, R6A
6F84  9d 06 68             DIVUB  R68, #06
6F87  9b 85 e0 00 68       CMPB   R68, [R84+E0]
6F8C  db 45                JC     6FD3
6F8E  9b 85 df 00 68       CMPB   R68, [R84+DF]
6F93  db 32                JC     6FC7
6F95  a3 87 62 00 6a       LD     R6A, [R86+62]
6F9A  c3 01 42 07 6a       ST     [0742], R6A
6F9F  8b 01 44 07 00       CMP    R00, [0744]
6FA4  d7 13                JNE    6FB9
6FA6  a3 87 64 00 6a       LD     R6A, [R86+64]
6FAB  c3 01 44 07 6a       ST     [0744], R6A
6FB0  b3 01 20 0c 6c       LDB    R6C, [0C20]
6FB5  15 6c                DECB   R6C
6FB7  20 5e                SJMP   7017
6FB9  a3 01 44 07 6c       LD     R6C, [0744]
6FBE  05 6c                DEC    R6C
6FC0  c3 01 44 07 6c       ST     [0744], R6C
6FC5  20 55                SJMP   701C
6FC7  a3 87 64 00 6a       LD     R6A, [R86+64]
6FCC  c3 01 44 07 6a       ST     [0744], R6A
6FD1  20 49                SJMP   701C
6FD3  a3 87 64 00 6a       LD     R6A, [R86+64]
6FD8  c3 01 44 07 6a       ST     [0744], R6A
6FDD  b3 01 20 0c 6c       LDB    R6C, [0C20]
6FE2  98 1b 6c             CMPB   R6C, R1B
6FE5  df 35                JE     701C
6FE7  8b 01 42 07 00       CMP    R00, [0742]
6FEC  d7 18                JNE    7006
6FEE  a3 87 62 00 6a       LD     R6A, [R86+62]
6FF3  c3 01 42 07 6a       ST     [0742], R6A
6FF8  b3 01 20 0c 6c       LDB    R6C, [0C20]
6FFD  98 1b 6c             CMPB   R6C, R1B
7000  db 12                JC     7014
7002  17 6c                INCB   R6C
7004  20 11                SJMP   7017
7006  a3 01 42 07 6c       LD     R6C, [0742]
700B  05 6c                DEC    R6C
700D  c3 01 42 07 6c       ST     [0742], R6C
7012  20 08                SJMP   701C
7014  b0 1b 6c             LDB    R6C, R1B
7017  c7 01 20 0c 6c       STB    [0C20], R6C
701C  e7 73 36             LJMP   A692
; DD98 floor lookup using current speed and load
701F  b0 9d 68             LDB    R68, R9D
7022  a3 01 bc 06 6e       LD     R6E, [06BC]
7027  69 02 00 6e          SUB    R6E, #0002
702B  ef 52 e3             LCALL  5380
702E  b0 a1 68             LDB    R68, RA1
7031  a3 01 bc 06 6e       LD     R6E, [06BC]
7036  69 04 00 6e          SUB    R6E, #0004
703A  ef 7c e3             LCALL  53B9
703D  a3 01 bc 06 6e       LD     R6E, [06BC]
7042  ef 0c e5             LCALL  5551
7045  b0 6c 69             LDB    R69, R6C
7048  11 68                CLRB   R68
704A  c3 01 40 07 68       ST     [0740], R68
704F  98 00 cc             CMPB   RCC, R00
7052  df 02                JE     7056
7054  20 b3                SJMP   7109
7056  a3 01 ba 06 6e       LD     R6E, [06BA]
705B  ef c8 e4             LCALL  5526
705E  b0 6c 76             LDB    R76, R6C
7061  51 81 b8 68          ANDB   R68, RB8, #81
7065  d7 03                JNE    706A
7067  36 a8 05             JBC    RA8.6, 706F
706A  a0 1a 74             LD     R74, R1A
706D  20 80                SJMP   70EF
706F  ad 03 68             LDBZE  R68, #03
7072  b3 01 77 02 74       LDB    R74, [0277]
7077  9b 69 76 02 74       CMPB   R74, [R68+276]
707C  db 05                JC     7083
707E  b3 69 76 02 74       LDB    R74, [R68+276]
7083  65 02 00 68          ADD    R68, #0002
7087  89 0b 00 68          CMP    R68, #000B
708B  d1 ea                JNH    7077
708D  b0 74 75             LDB    R75, R74
7090  11 74                CLRB   R74
7092  08 01 74             SHR    R74, #01
7095  9f 85 2e 00 74       DIVUB  R74, [R84+2E]
709A  d5 03                JNV    709F
709C  b1 ff 74             LDB    R74, #FF
709F  58 74 1b 74          SUBB   R74, R1B, R74
70A3  d3 15                JNC    70BA
70A5  7f 85 29 00 74       MULUB  R74, [R84+29]
70AA  08 03 74             SHR    R74, #03
70AD  67 01 08 03 74       ADD    R74, [0308]
70B2  d3 1d                JNC    70D1
70B4  a1 ff ff 74          LD     R74, #FFFF
70B8  20 17                SJMP   70D1
70BA  13 74                NEGB   R74
70BC  7f 85 29 00 74       MULUB  R74, [R84+29]
70C1  08 03 74             SHR    R74, #03
70C4  a3 01 08 03 68       LD     R68, [0308]
70C9  48 74 68 74          SUB    R74, R68, R74
70CD  db 02                JC     70D1
70CF  01 74                CLR    R74
70D1  9b 85 28 00 75       CMPB   R75, [R84+28]
70D6  d3 10                JNC    70E8
70D8  9b 85 27 00 75       CMPB   R75, [R84+27]
70DD  d1 10                JNH    70EF
70DF  b3 85 27 00 75       LDB    R75, [R84+27]
70E4  11 74                CLRB   R74
70E6  20 07                SJMP   70EF
70E8  b3 85 28 00 75       LDB    R75, [R84+28]
70ED  11 74                CLRB   R74
70EF  7c 75 76             MULUB  R76, R75
70F2  64 76 76             ADD    R76, R76
70F5  d3 05                JNC    70FC
70F7  b1 ff 77             LDB    R77, #FF
70FA  20 05                SJMP   7101
70FC  c3 01 08 03 74       ST     [0308], R74
7101  c4 17 77             STB    R17, R77
7104  c7 01 0a 03 77       STB    [030A], R77
7109  e7 a5 35             LJMP   A6B1
; Oxygen input ADC high byte from 0515
710C  b3 01 15 05 69       LDB    R69, [0515]
7111  11 6e                CLRB   R6E
7113  b3 01 69 0c 6a       LDB    R6A, [0C69]
7118  9b 85 cb 00 69       CMPB   R69, [R84+CB]
711D  d9 11                JH     7130
711F  9b 85 cc 00 69       CMPB   R69, [R84+CC]
7124  d3 0f                JNC    7135
7126  3e 6a 19             JBS    R6A.6, 7142
7129  c7 01 a7 02 69       STB    [02A7], R69
712E  20 12                SJMP   7142
7130  b1 01 6e             LDB    R6E, #01
7133  20 0d                SJMP   7142
7135  3b a6 07             JBS    RA6.3, 713F
7138  c7 01 a7 02 69       STB    [02A7], R69
713D  20 58                SJMP   7197
713F  b1 02 6e             LDB    R6E, #02
7142  b3 01 ff 06 6c       LDB    R6C, [06FF]
7147  98 00 6e             CMPB   R6E, R00
714A  d7 13                JNE    715F
714C  98 00 6c             CMPB   R6C, R00
714F  df 03                JE     7154
7151  e0 6c 3e             DJNZ   R6C, 7192
7154  36 6a 3b             JBC    R6A.6, 7192
7157  71 bf 6a             ANDB   R6A, #BF
715A  91 80 6a             ORB    R6A, #80
715D  20 2e                SJMP   718D
715F  36 6a 07             JBC    R6A.6, 7169
7162  9b 85 c4 00 6c       CMPB   R6C, [R84+C4]
7167  db 2e                JC     7197
7169  b3 01 9d 00 68       LDB    R68, [009D]
716E  b3 01 15 05 69       LDB    R69, [0515]
7173  b3 85 c3 00 70       LDB    R70, [R84+C3]
7178  b3 85 c4 00 71       LDB    R71, [R84+C4]
717D  b1 4b 6b             LDB    R6B, #4B
7180  b1 00 6d             LDB    R6D, #00
7183  b1 07 6f             LDB    R6F, #07
7186  a1 68 0c 72          LD     R72, #0C68
718A  ef bc e4             LCALL  5649
718D  c7 01 69 0c 6a       STB    [0C69], R6A
7192  c7 01 ff 06 6c       STB    [06FF], R6C
7197  30 b8 02             JBC    RB8.0, 719C
719A  22 01                SJMP   739D
719C  b3 01 69 0c 68       LDB    R68, [0C69]
71A1  36 68 02             JBC    R68.6, 71A6
71A4  21 f7                SJMP   739D
71A6  b3 01 a7 02 68       LDB    R68, [02A7]
71AB  3e a6 15             JBS    RA6.6, 71C3
71AE  9b 01 4f 03 68       CMPB   R68, [034F]
71B3  db 02                JC     71B7
71B5  21 a4                SJMP   735B
71B7  91 60 a6             ORB    RA6, #60
71BA  a1 00 c0 6a          LD     R6A, #C000
71BE  c3 01 64 03 6a       ST     [0364], R6A
71C3  3a a4 02             JBS    RA4.2, 71C8
71C6  21 93                SJMP   735B
71C8  37 a4 02             JBC    RA4.7, 71CD
71CB  21 8e                SJMP   735B
71CD  9b 01 54 03 68       CMPB   R68, [0354]
71D2  db 44                JC     7218
71D4  a3 01 50 03 6a       LD     R6A, [0350]
71D9  b3 85 cd 00 6c       LDB    R6C, [R84+CD]
71DE  ef 43 e5             LCALL  5724
71E1  c3 01 50 03 6a       ST     [0350], R6A
71E6  77 85 c7 00 6b       ADDB   R6B, [R84+C7]
71EB  d3 03                JNC    71F0
71ED  b1 ff 6b             LDB    R6B, #FF
71F0  36 a5 1e             JBC    RA5.6, 7211
71F3  b3 01 56 03 68       LDB    R68, [0356]
71F8  74 68 6b             ADDB   R6B, R68
71FB  d3 03                JNC    7200
71FD  b1 ff 6b             LDB    R6B, #FF
7200  7b 85 c2 00 68       SUBB   R68, [R84+C2]
7205  db 05                JC     720C
7207  71 bf a5             ANDB   RA5, #BF
720A  11 68                CLRB   R68
720C  c7 01 56 03 68       STB    [0356], R68
7211  c7 01 54 03 6b       STB    [0354], R6B
7216  20 29                SJMP   7241
7218  9b 01 55 03 68       CMPB   R68, [0355]
721D  d9 02                JH     7221
721F  21 3a                SJMP   735B
7221  a3 01 4e 03 6a       LD     R6A, [034E]
7226  b3 85 cd 00 6c       LDB    R6C, [R84+CD]
722B  ef f6 e4             LCALL  5724
722E  c3 01 4e 03 6a       ST     [034E], R6A
7233  7b 85 c7 00 6b       SUBB   R6B, [R84+C7]
7238  db 02                JC     723C
723A  11 6b                CLRB   R6B
723C  c7 01 55 03 6b       STB    [0355], R6B
7241  b3 01 54 03 68       LDB    R68, [0354]
7246  9b 01 55 03 68       CMPB   R68, [0355]
724B  d3 1b                JNC    7268
724D  af 01 51 03 68       LDBZE  R68, [0351]
7252  77 01 4f 03 68       ADDB   R68, [034F]
7257  d3 02                JNC    725B
7259  17 69                INCB   R69
725B  08 01 68             SHR    R68, #01
725E  c7 01 54 03 68       STB    [0354], R68
7263  c7 01 55 03 68       STB    [0355], R68
7268  11 6e                CLRB   R6E
726A  9b 01 66 03 00       CMPB   R00, [0366]
726F  df 02                JE     7273
7271  20 b0                SJMP   7323
7273  32 a7 05             JBC    RA7.2, 727B
7276  3b a7 02             JBS    RA7.3, 727B
7279  20 a8                SJMP   7323
727B  b3 85 c8 00 69       LDB    R69, [R84+C8]
7280  a3 01 4e 03 6a       LD     R6A, [034E]
7285  6b 01 50 03 6a       SUB    R6A, [0350]
728A  98 6b 69             CMPB   R69, R6B
728D  d1 17                JNH    72A6
728F  33 a7 05             JBC    RA7.3, 7297
7292  b1 04 6e             LDB    R6E, #04
7295  20 12                SJMP   72A9
7297  91 04 a7             ORB    RA7, #04
729A  b1 08 68             LDB    R68, #08
729D  a1 f4 01 6a          LD     R6A, #01F4
72A1  ef 34 4c             LCALL  BED8
72A4  20 7d                SJMP   7323
72A6  71 f3 a7             ANDB   RA7, #F3
72A9  b3 01 6e 0c 6a       LDB    R6A, [0C6E]
72AE  98 00 6e             CMPB   R6E, R00
72B1  d7 0b                JNE    72BE
72B3  36 6a 2a             JBC    R6A.6, 72E0
72B6  71 bf 6a             ANDB   R6A, #BF
72B9  91 80 6a             ORB    R6A, #80
72BC  20 1d                SJMP   72DB
72BE  3e 6a 1f             JBS    R6A.6, 72E0
72C1  b3 01 9d 00 68       LDB    R68, [009D]
72C6  b3 01 15 05 69       LDB    R69, [0515]
72CB  b1 cd 6b             LDB    R6B, #CD
72CE  b1 00 6d             LDB    R6D, #00
72D1  b1 08 6f             LDB    R6F, #08
72D4  a1 6d 0c 72          LD     R72, #0C6D
72D8  ef d1 e3             LCALL  56AC
72DB  c7 01 6e 0c 6a       STB    [0C6E], R6A
72E0  36 6a 40             JBC    R6A.6, 7323
72E3  b1 ff 68             LDB    R68, #FF
72E6  5b 85 c8 00 68 69    SUBB   R69, R68, [R84+C8]
72EC  11 68                CLRB   R68
72EE  c7 01 55 03 69       STB    [0355], R69
72F3  c7 01 52 03 69       STB    [0352], R69
72F8  c3 01 4e 03 68       ST     [034E], R68
72FD  b3 85 c9 00 69       LDB    R69, [R84+C9]
7302  c3 01 50 03 68       ST     [0350], R68
7307  c7 01 54 03 69       STB    [0354], R69
730C  c7 01 53 03 69       STB    [0353], R69
7311  71 bf a6             ANDB   RA6, #BF
7314  91 01 a6             ORB    RA6, #01
7317  b3 85 32 00 68       LDB    R68, [R84+32]
731C  c7 01 66 03 68       STB    [0366], R68
7321  20 7a                SJMP   739D
; CF0B and CF0C fractions of signal span above 0351
7323  b3 01 4f 03 68       LDB    R68, [034F]
7328  7b 01 51 03 68       SUBB   R68, [0351]
732D  db 02                JC     7331
732F  11 68                CLRB   R68
7331  5f 85 c5 00 68 6a    MULUB  R6A, R68, [R84+C5]
7337  5f 85 c6 00 68 6c    MULUB  R6C, R68, [R84+C6]
733D  77 01 51 03 6b       ADDB   R6B, [0351]
7342  d3 03                JNC    7347
7344  b1 ff 6b             LDB    R6B, #FF
7347  c7 01 52 03 6b       STB    [0352], R6B
734C  77 01 51 03 6d       ADDB   R6D, [0351]
7351  d3 03                JNC    7356
7353  b1 ff 6d             LDB    R6D, #FF
7356  c7 01 53 03 6d       STB    [0353], R6D
; Lambda switching thresholds 0352 and 0353
735B  b3 01 53 03 6d       LDB    R6D, [0353]
7360  b3 01 52 03 6b       LDB    R6B, [0352]
7365  30 a4 0c             JBC    RA4.0, 7374
7368  9b 01 a7 02 6d       CMPB   R6D, [02A7]
736D  d3 0f                JNC    737E
736F  71 fe a4             ANDB   RA4, #FE
7372  20 0a                SJMP   737E
7374  9b 01 a7 02 6b       CMPB   R6B, [02A7]
7379  d9 03                JH     737E
737B  91 01 a4             ORB    RA4, #01
737E  32 a4 1c             JBC    RA4.2, 739D
7381  51 03 a4 68          ANDB   R68, RA4, #03
7385  df 16                JE     739D
7387  99 03 68             CMPB   R68, #03
738A  df 11                JE     739D
738C  b3 01 66 03 68       LDB    R68, [0366]
7391  98 00 68             CMPB   R68, R00
7394  df 07                JE     739D
7396  15 68                DECB   R68
7398  c7 01 66 03 68       STB    [0366], R68
739D  e7 11 33             LJMP   A6B1
73A0  a0 9a 74             LD     R74, R9A
73A3  ef c6 08             LCALL  7C6C
73A6  8b 87 28 00 9a       CMP    R9A, [R86+28]
73AB  db 25                JC     73D2
73AD  a3 01 4c 03 68       LD     R68, [034C]
73B2  08 02 68             SHR    R68, #02
73B5  37 6b 10             JBC    R6B.7, 73C8
73B8  03 6a                NEG    R6A
73BA  88 6a 68             CMP    R68, R6A
73BD  db 13                JC     73D2
73BF  03 68                NEG    R68
73C1  c3 01 6c 02 68       ST     [026C], R68
73C6  20 0a                SJMP   73D2
73C8  88 6a 68             CMP    R68, R6A
73CB  db 05                JC     73D2
73CD  c3 01 6c 02 68       ST     [026C], R68
73D2  b3 01 69 0c 68       LDB    R68, [0C69]
73D7  36 68 03             JBC    R68.6, 73DD
73DA  e7 07 05             LJMP   78E4
73DD  51 c0 b8 68          ANDB   R68, RB8, #C0
73E1  df 03                JE     73E6
73E3  e7 fe 04             LJMP   78E4
73E6  38 a7 03             JBS    RA7.0, 73EC
73E9  e7 f8 04             LJMP   78E4
; Combined request routes to feedback inhibit
73EC  9b 01 b9 03 00       CMPB   R00, [03B9]
73F1  d7 10                JNE    7403
73F3  38 bc 0d             JBS    RBC.0, 7403
73F6  51 03 c5 68          ANDB   R68, RC5, #03
73FA  d7 07                JNE    7403
73FC  41 04 04 b8 68       AND    R68, RB8, #0404
7401  df 0c                JE     740F
7403  91 10 c1             ORB    RC1, #10
7406  b1 0f 68             LDB    R68, #0F
7409  ef b2 4b             LCALL  BFBE
740C  e7 d5 04             LJMP   78E4
740F  34 c1 11             JBC    RC1.4, 7423
7412  b1 0f 68             LDB    R68, #0F
7415  a3 87 14 00 6a       LD     R6A, [R86+14]
741A  ef bb 4a             LCALL  BED8
741D  91 20 c1             ORB    RC1, #20
7420  71 ef c1             ANDB   RC1, #EF
7423  36 a4 03             JBC    RA4.6, 7429
7426  e7 bb 04             LJMP   78E4
7429  9b 85 3a 00 9d       CMPB   R9D, [R84+3A]
742E  db 03                JC     7433
7430  e7 b1 04             LJMP   78E4

; Feedback step by RA4 bits 1:0 and speed/load
7645  b0 9d 68             LDB    R68, R9D
7648  a3 01 ae 06 6e       LD     R6E, [06AE]
764D  69 02 00 6e          SUB    R6E, #0002
7651  ef 2c dd             LCALL  5380
7654  b0 a1 68             LDB    R68, RA1
7657  a3 01 ae 06 6e       LD     R6E, [06AE]
765C  69 04 00 6e          SUB    R6E, #0004
7660  ef 56 dd             LCALL  53B9
7663  38 a4 5c             JBS    RA4.0, 76C2
7666  39 a4 19             JBS    RA4.1, 7682
7669  a3 01 ae 06 6e       LD     R6E, [06AE]
766E  ef e0 de             LCALL  5551
7671  11 6d                CLRB   R6D
7673  7f 85 35 00 6c       MULUB  R6C, [R84+35]
7678  c3 01 5c 03 6c       ST     [035C], R6C
767D  71 df a5             ANDB   RA5, #DF
7680  20 29                SJMP   76AB
7682  91 20 a5             ORB    RA5, #20
7685  71 fd a4             ANDB   RA4, #FD
7688  a3 01 b0 06 6e       LD     R6E, [06B0]
768D  ef c1 de             LCALL  5551
7690  11 6d                CLRB   R6D
7692  7f 85 36 00 6c       MULUB  R6C, [R84+36]
7697  33 b8 11             JBC    RB8.3, 76AB
769A  b3 01 58 03 68       LDB    R68, [0358]
769F  15 68                DECB   R68
76A1  c7 01 58 03 68       STB    [0358], R68
76A6  d7 03                JNE    76AB
76A8  91 10 a4             ORB    RA4, #10
76AB  67 01 5c 02 6c       ADD    R6C, [025C]
76B0  db 09                JC     76BB
76B2  8b 01 64 03 6c       CMP    R6C, [0364]
76B7  db 02                JC     76BB
76B9  20 6e                SJMP   7729
76BB  a3 01 64 03 6c       LD     R6C, [0364]
76C0  20 67                SJMP   7729
76C2  31 a4 19             JBC    RA4.1, 76DE
76C5  a3 01 aa 06 6e       LD     R6E, [06AA]
76CA  ef 84 de             LCALL  5551
76CD  11 6d                CLRB   R6D
76CF  7f 85 35 00 6c       MULUB  R6C, [R84+35]
76D4  c3 01 5c 03 6c       ST     [035C], R6C
76D9  71 df a5             ANDB   RA5, #DF
76DC  20 29                SJMP   7707
76DE  91 20 a5             ORB    RA5, #20
76E1  91 02 a4             ORB    RA4, #02
76E4  a3 01 ac 06 6e       LD     R6E, [06AC]
76E9  ef 65 de             LCALL  5551
76EC  11 6d                CLRB   R6D
76EE  7f 85 36 00 6c       MULUB  R6C, [R84+36]
76F3  33 b8 11             JBC    RB8.3, 7707
76F6  b3 01 58 03 68       LDB    R68, [0358]
76FB  15 68                DECB   R68
76FD  c7 01 58 03 68       STB    [0358], R68
7702  d7 03                JNE    7707
7704  91 10 a4             ORB    RA4, #10
7707  a3 01 5c 02 68       LD     R68, [025C]
770C  48 6c 68 6c          SUB    R6C, R68, R6C
7710  3b b8 07             JBS    RB8.3, 771A
7713  a3 01 62 03 68       LD     R68, [0362]
7718  20 05                SJMP   771F
771A  a3 01 60 03 68       LD     R68, [0360]
771F  d3 05                JNC    7726
7721  88 68 6c             CMP    R6C, R68
7724  db 03                JC     7729
7726  a0 68 6c             LD     R6C, R68
7729  c3 01 5c 02 6c       ST     [025C], R6C

; Combine 025C and 0288 into RA2
7959  a3 01 5c 02 6c       LD     R6C, [025C]
795E  a3 01 88 02 6e       LD     R6E, [0288]
7963  88 1a 6c             CMP    R6C, R1A
7966  d3 0e                JNC    7976
7968  68 1a 6c             SUB    R6C, R1A
796B  64 6e 6c             ADD    R6C, R6E
796E  d3 12                JNC    7982
7970  a1 ff ff 6c          LD     R6C, #FFFF
7974  20 0c                SJMP   7982
7976  48 6c 1a 68          SUB    R68, R1A, R6C
797A  48 68 6e 6c          SUB    R6C, R6E, R68
797E  db 02                JC     7982
7980  01 6c                CLR    R6C
7982  c0 a2 6c             ST     RA2, R6C
7985  f0                   RET
7986  a3 01 8c 03 68       LD     R68, [038C]
798B  89 00 04 68          CMP    R68, #0400
798F  d1 04                JNH    7995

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
; Coolant input into DAEC via 0678, fine speed threshold to 04DE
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

; Compare R9C against 04DE, both in 8 RPM bins
9446  9b 01 de 04 9c       CMPB   R9C, [04DE]
944B  db 02                JC     944F
944D  20 e9                SJMP   9538
944F  b1 03 68             LDB    R68, #03

; Full-load recognition sets RB8.2
968E  32 c2 47             JBC    RC2.2, 96D8
9691  91 04 b8             ORB    RB8, #04
9694  34 c2 39             JBC    RC2.4, 96D0
9697  71 fd b8             ANDB   RB8, #FD
969A  91 40 c0             ORB    RC0, #40
969D  91 80 b9             ORB    RB9, #80
96A0  c3 01 9c 03 00       ST     [039C], R00
96A5  37 c1 05             JBC    RC1.7, 96AD
96A8  71 fb b8             ANDB   RB8, #FB
96AB  21 91                SJMP   983E
96AD  fa                   DI
96AE  a1 b4 2a 24          LD     R24, #2AB4
96B2  c3 51 5e 04 24       ST     [R50+45E], R24
96B7  65 02 00 50          ADD    R50, #0002
96BB  61 3e 00 50          AND    R50, #003E
96BF  fb                   EI
96C0  71 fd b8             ANDB   RB8, #FD
96C3  b1 12 68             LDB    R68, #12
96C6  a3 87 5c 00 6a       LD     R6A, [R86+5C]
96CB  ef 0a 28             LCALL  BED8
96CE  20 b3                SJMP   9783
96D0  37 c1 ed             JBC    RC1.7, 96C0
96D3  71 fb b8             ANDB   RB8, #FB
96D6  20 3f                SJMP   9717

; Overrun entry checks
99A3  9b 01 48 03 9c       CMPB   R9C, [0348]
99A8  d3 67                JNC    9A11
99AA  37 4f 02             JBC    R4F.7, 99AF
99AD  20 94                SJMP   9A43
99AF  b3 01 a6 03 6c       LDB    R6C, [03A6]
99B4  77 01 a7 03 6c       ADDB   R6C, [03A7]
99B9  d3 02                JNC    99BD
99BB  20 86                SJMP   9A43
99BD  98 6c 9d             CMPB   R9D, R6C
99C0  db 02                JC     99C4
99C2  20 7f                SJMP   9A43
99C4  9b 85 77 00 9d       CMPB   R9D, [R84+77]
99C9  db 0c                JC     99D7
99CB  a3 01 b6 02 6a       LD     R6A, [02B6]
99D0  8b 87 20 00 6a       CMP    R6A, [R86+20]
99D5  de 6c                JLT    9A43
99D7  71 fd c1             ANDB   RC1, #FD
99DA  32 c0 66             JBC    RC0.2, 9A43
99DD  71 c7 b9             ANDB   RB9, #C7
99E0  61 fb fc c0          AND    RC0, #FCFB
99E4  91 04 b9             ORB    RB9, #04
99E7  c3 01 aa 03 00       ST     [03AA], R00
99EC  c3 01 ae 03 00       ST     [03AE], R00
99F1  c3 01 ac 03 00       ST     [03AC], R00
99F6  b3 85 74 00 68       LDB    R68, [R84+74]
99FB  c7 01 a7 03 68       STB    [03A7], R68
9A00  a3 87 66 00 68       LD     R68, [R86+66]
9A05  c3 01 a8 03 68       ST     [03A8], R68
9A0A  c7 01 b1 03 00       STB    [03B1], R00
9A0F  21 dc                SJMP   9BED
9A11  71 df b9             ANDB   RB9, #DF
9A14  71 fb c0             ANDB   RC0, #FB
9A17  91 08 b8             ORB    RB8, #08
9A1A  c3 01 e8 02 1a       ST     [02E8], R1A
9A1F  e7 e2 fb             LJMP   9604
9A22  c3 01 e8 02 1a       ST     [02E8], R1A
9A27  71 df b9             ANDB   RB9, #DF
9A2A  61 fb fd c0          AND    RC0, #FDFB
9A2E  34 c2 0d             JBC    RC2.4, 9A3E
9A31  91 80 b9             ORB    RB9, #80
9A34  91 40 c0             ORB    RC0, #40
9A37  c3 01 9c 03 00       ST     [039C], R00
9A3C  26 00                SJMP   983E
9A3E  91 02 b8             ORB    RB8, #02
9A41  24 d4                SJMP   9717
9A43  a1 9e 99 90          LD     R90, #999E
9A47  fa                   DI
9A48  a1 40 c3 24          LD     R24, #C340
9A4C  c3 51 5e 04 24       ST     [R50+45E], R24
9A51  65 02 00 50          ADD    R50, #0002
9A55  61 3e 00 50          AND    R50, #003E
9A59  fb                   EI
9A5A  fa                   DI
9A5B  a1 31 a6 24          LD     R24, #A631
9A5F  c3 51 5e 04 24       ST     [R50+45E], R24
9A64  65 02 00 50          ADD    R50, #0002
9A68  61 3e 00 50          AND    R50, #003E
9A6C  fb                   EI
9A6D  21 b2                SJMP   9C21
; Overrun speed and throttle exit paths, clear RC0.3 and recombine
9A6F  31 c2 02             JBC    RC2.1, 9A74
9A72  20 c3                SJMP   9B37
9A74  b3 01 a6 03 6c       LDB    R6C, [03A6]
9A79  98 6c 9d             CMPB   R9D, R6C
9A7C  d3 02                JNC    9A80
9A7E  20 92                SJMP   9B12
9A80  71 fb b9             ANDB   RB9, #FB
9A83  71 f7 c0             ANDB   RC0, #F7
9A86  91 03 c1             ORB    RC1, #03
9A89  ef 1b 16             LCALL  B0A7
9A8C  9b 85 77 00 9d       CMPB   R9D, [R84+77]
9A91  db 38                JC     9ACB
9A93  a3 01 b6 02 68       LD     R68, [02B6]
9A98  8b 87 20 00 68       CMP    R68, [R86+20]
9A9D  d6 2c                JGE    9ACB
9A9F  91 08 b9             ORB    RB9, #08
9AA2  b3 01 3e 02 68       LDB    R68, [023E]
9AA7  a3 01 48 06 6e       LD     R6E, [0648]
9AAC  69 02 00 6e          SUB    R6E, #0002
9AB0  ef c0 b9             LCALL  5473
9AB3  a3 01 48 06 6e       LD     R6E, [0648]
9AB8  ef 1a bb             LCALL  55D5
9ABB  64 1a 6c             ADD    R6C, R1A
9ABE  67 01 ae 03 6c       ADD    R6C, [03AE]
9AC3  d3 30                JNC    9AF5
9AC5  a1 ff ff 6c          LD     R6C, #FFFF
9AC9  20 2a                SJMP   9AF5
9ACB  91 10 b9             ORB    RB9, #10
9ACE  b3 01 3e 02 68       LDB    R68, [023E]
9AD3  a3 01 44 06 6e       LD     R6E, [0644]
9AD8  69 02 00 6e          SUB    R6E, #0002
9ADC  ef 94 b9             LCALL  5473
9ADF  a3 01 44 06 6e       LD     R6E, [0644]
9AE4  ef ee ba             LCALL  55D5
9AE7  64 1a 6c             ADD    R6C, R1A
9AEA  67 01 ae 03 6c       ADD    R6C, [03AE]
9AEF  d3 04                JNC    9AF5
9AF1  a1 ff ff 6c          LD     R6C, #FFFF
9AF5  64 1a 6c             ADD    R6C, R1A
9AF8  c3 01 ac 03 6c       ST     [03AC], R6C
9AFD  91 03 c1             ORB    RC1, #03
9B00  9b 01 48 03 9c       CMPB   R9C, [0348]
9B05  db 06                JC     9B0D
9B07  91 08 b8             ORB    RB8, #08
9B0A  e7 f7 fa             LJMP   9604
9B0D  91 20 b9             ORB    RB9, #20
9B10  27 31                SJMP   9A43
9B12  3f 4f 17             JBS    R4F.7, 9B2C
9B15  9b 85 77 00 9d       CMPB   R9D, [R84+77]
9B1A  d3 02                JNC    9B1E
9B1C  20 cf                SJMP   9BED
9B1E  a3 01 b6 02 68       LD     R68, [02B6]
9B23  8b 87 20 00 68       CMP    R68, [R86+20]
9B28  de 02                JLT    9B2C
9B2A  20 c1                SJMP   9BED
9B2C  71 fb b9             ANDB   RB9, #FB
9B2F  71 f7 c0             ANDB   RC0, #F7
9B32  ef 72 15             LCALL  B0A7
9B35  27 68                SJMP   9A9F
9B37  91 10 b9             ORB    RB9, #10
9B3A  71 fb b9             ANDB   RB9, #FB
9B3D  71 f7 c0             ANDB   RC0, #F7
9B40  91 03 c1             ORB    RC1, #03
9B43  ef 61 15             LCALL  B0A7
9B46  34 c2 3d             JBC    RC2.4, 9B86
9B49  b3 01 3e 02 68       LDB    R68, [023E]
9B4E  a3 01 48 06 6e       LD     R6E, [0648]
9B53  69 02 00 6e          SUB    R6E, #0002
9B57  ef 19 b9             LCALL  5473
9B5A  a3 01 48 06 6e       LD     R6E, [0648]
9B5F  ef 73 ba             LCALL  55D5
9B62  64 1a 6c             ADD    R6C, R1A
9B65  67 01 ae 03 6c       ADD    R6C, [03AE]
9B6A  d3 04                JNC    9B70
9B6C  a1 ff ff 6c          LD     R6C, #FFFF
9B70  64 1a 6c             ADD    R6C, R1A
9B73  c3 01 ac 03 6c       ST     [03AC], R6C
9B78  91 80 b9             ORB    RB9, #80
9B7B  91 40 c0             ORB    RC0, #40
9B7E  c3 01 9c 03 00       ST     [039C], R00
9B83  e7 b8 fc             LJMP   983E
9B86  b3 01 3e 02 68       LDB    R68, [023E]
9B8B  a3 01 46 06 6e       LD     R6E, [0646]
9B90  69 02 00 6e          SUB    R6E, #0002
9B94  ef dc b8             LCALL  5473
9B97  a3 01 46 06 6e       LD     R6E, [0646]
9B9C  ef 36 ba             LCALL  55D5
9B9F  64 1a 6c             ADD    R6C, R1A
9BA2  67 01 ae 03 6c       ADD    R6C, [03AE]
9BA7  d3 04                JNC    9BAD
9BA9  a1 ff ff 6c          LD     R6C, #FFFF
9BAD  64 1a 6c             ADD    R6C, R1A
9BB0  c3 01 ac 03 6c       ST     [03AC], R6C
9BB5  b0 9d 68             LDB    R68, R9D
9BB8  a3 01 56 06 6e       LD     R6E, [0656]
9BBD  69 02 00 6e          SUB    R6E, #0002
9BC1  ef af b8             LCALL  5473
9BC4  b3 01 3e 02 68       LDB    R68, [023E]
9BC9  a3 01 56 06 6e       LD     R6E, [0656]
9BCE  69 04 00 6e          SUB    R6E, #0004
9BD2  ef b8 b8             LCALL  548D
9BD5  a3 01 56 06 6e       LD     R6E, [0656]
9BDA  ef 05 ba             LCALL  55E2
9BDD  c3 01 e8 02 00       ST     [02E8], R00
9BE2  c7 01 e9 02 6c       STB    [02E9], R6C
9BE7  91 02 b8             ORB    RB8, #02
9BEA  e7 2a fb             LJMP   9717
9BED  a1 6f 9a 90          LD     R90, #9A6F
; Queue C340
9BF1  fa                   DI
9BF2  a1 40 c3 24          LD     R24, #C340
9BF6  c3 51 5e 04 24       ST     [R50+45E], R24
9BFB  65 02 00 50          ADD    R50, #0002
9BFF  61 3e 00 50          AND    R50, #003E
9C03  fb                   EI
9C04  fa                   DI
9C05  a1 ac a4 24          LD     R24, #A4AC
9C09  c3 51 5e 04 24       ST     [R50+45E], R24
9C0E  65 02 00 50          ADD    R50, #0002
9C12  61 3e 00 50          AND    R50, #003E
9C16  fb                   EI
9C17  b1 06 6a             LDB    R6A, #06
9C1A  c7 01 b0 03 6a       STB    [03B0], R6A
9C1F  20 00                SJMP   9C21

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

; CEE1 into global multiplier 0386
9DB7  af 85 9b 00 68       LDBZE  R68, [R84+9B]
9DBC  09 04 68             SHL    R68, #04
9DBF  65 00 08 68          ADD    R68, #0800
9DC3  c3 01 86 03 68       ST     [0386], R68
; DA3C word curve to 04E6, initial pulse path
9DC8  b3 01 3e 02 68       LDB    R68, [023E]
9DCD  a3 01 6a 06 6e       LD     R6E, [066A]
9DD2  69 02 00 6e          SUB    R6E, #0002
9DD6  ef a7 b5             LCALL  5380
9DD9  a3 01 6a 06 6e       LD     R6E, [066A]
9DDE  ef 59 b7             LCALL  553A
9DE1  c3 01 e6 04 6c       ST     [04E6], R6C
9DE6  c3 01 7c 03 00       ST     [037C], R00
9DEB  b3 01 3e 02 68       LDB    R68, [023E]
9DF0  a3 01 78 06 6e       LD     R6E, [0678]
9DF5  69 02 00 6e          SUB    R6E, #0002
9DF9  ef 84 b5             LCALL  5380
9DFC  a3 01 78 06 6e       LD     R6E, [0678]
9E01  ef 22 b7             LCALL  5526
9E04  c3 01 de 04 6c       ST     [04DE], R6C
9E09  34 ba 1b             JBC    RBA.4, 9E27
9E0C  b3 01 3e 02 68       LDB    R68, [023E]
9E11  a3 01 68 06 6e       LD     R6E, [0668]
9E16  69 02 00 6e          SUB    R6E, #0002
9E1A  ef 63 b5             LCALL  5380
9E1D  a3 01 68 06 6e       LD     R6E, [0668]
9E22  ef 01 b7             LCALL  5526
9E25  20 03                SJMP   9E2A
9E27  b1 ff 6c             LDB    R6C, #FF
9E2A  11 6d                CLRB   R6D
9E2C  07 6c                INC    R6C
9E2E  6f 01 e6 04 6c       MULU   R6C, [04E6]
9E33  0d 08 6c             SHLL   R6C, #08
9E36  af 89 05 00 68       LDBZE  R68, [R88+05]
9E3B  09 04 68             SHL    R68, #04
9E3E  65 00 08 68          ADD    R68, #0800
9E42  4c 6e 68 6c          MULU   R6C, R68, R6E
9E46  0d 04 6c             SHLL   R6C, #04
9E49  d3 04                JNC    9E4F
9E4B  a1 ff ff 6e          LD     R6E, #FFFF
9E4F  4f 01 86 03 6e 6c    MULU   R6C, R6E, [0386]
9E55  0d 04 6c             SHLL   R6C, #04
9E58  d3 04                JNC    9E5E
9E5A  a1 ff ff 6e          LD     R6E, #FFFF
; Add the same voltage offset as 62E3 before publishing to 01DF/01E1
9E5E  67 01 88 03 6e       ADD    R6E, [0388]
9E63  d3 04                JNC    9E69
9E65  a1 ff ff 6e          LD     R6E, #FFFF
9E69  c3 01 e6 04 6e       ST     [04E6], R6E
9E6E  a0 6e 6a             LD     R6A, R6E
9E71  b3 01 de 01 68       LDB    R68, [01DE]
9E76  36 10 f8             JBC    R10.6, 9E71
9E79  17 68                INCB   R68
9E7B  71 01 68             ANDB   R68, #01
9E7E  11 69                CLRB   R69
9E80  64 68 68             ADD    R68, R68
9E83  c7 69 df 01 6a       STB    [R68+1DF], R6A
9E88  36 10 f8             JBC    R10.6, 9E83
9E8B  c7 69 e0 01 6b       STB    [R68+1E0], R6B
9E90  36 10 f8             JBC    R10.6, 9E8B
9E93  18 01 68             SHRB   R68, #01
9E96  c7 01 de 01 68       STB    [01DE], R68
9E9B  36 10 f8             JBC    R10.6, 9E96

9F5D  38 ba 53             JBS    RBA.0, 9FB3
9F60  c3 01 7c 03 00       ST     [037C], R00
; D9FE post-start weight
9F65  b3 01 3d 02 68       LDB    R68, [023D]
9F6A  a3 01 64 06 6e       LD     R6E, [0664]
9F6F  69 02 00 6e          SUB    R6E, #0002
9F73  ef 0a b4             LCALL  5380
9F76  b3 01 3e 02 68       LDB    R68, [023E]
9F7B  a3 01 64 06 6e       LD     R6E, [0664]
9F80  69 04 00 6e          SUB    R6E, #0004
9F84  ef 32 b4             LCALL  53B9
9F87  a3 01 64 06 6e       LD     R6E, [0664]
9F8C  ef c2 b5             LCALL  5551
9F8F  c7 01 81 03 78       STB    [0381], R78
9F94  c7 01 82 03 7a       STB    [0382], R7A
9F99  c7 01 83 03 81       STB    [0383], R81
9F9E  71 01 82             ANDB   R82, #01
9FA1  c7 01 84 03 82       STB    [0384], R82
9FA6  c7 01 85 03 83       STB    [0385], R83
9FAB  c7 01 80 03 6c       STB    [0380], R6C
9FB0  91 09 ba             ORB    RBA, #09
9FB3  a3 01 7c 03 68       LD     R68, [037C]
9FB8  a3 01 60 06 6e       LD     R6E, [0660]
9FBD  69 02 00 6e          SUB    R6E, #0002
9FC1  ef 2f b4             LCALL  53F3
9FC4  3d b6 1d             JBS    RB6.5, 9FE4
9FC7  a3 01 7c 03 76       LD     R76, [037C]
9FCC  33 b6 06             JBC    RB6.3, 9FD5
9FCF  65 04 00 76          ADD    R76, #0004
9FD3  20 04                SJMP   9FD9
9FD5  65 02 00 76          ADD    R76, #0002
9FD9  d3 04                JNC    9FDF
9FDB  a1 ff ff 76          LD     R76, #FFFF
9FDF  c3 01 7c 03 76       ST     [037C], R76
9FE4  af 01 81 03 78       LDBZE  R78, [0381]
9FE9  af 01 82 03 7a       LDBZE  R7A, [0382]
9FEE  b3 01 83 03 81       LDB    R81, [0383]
9FF3  b3 01 85 03 83       LDB    R83, [0385]
9FF8  93 01 84 03 82       ORB    R82, [0384]
9FFD  a3 01 60 06 6e       LD     R6E, [0660]
A002  ef 4c b5             LCALL  5551
A005  99 00 6c             CMPB   R6C, #00
A008  d7 1a                JNE    A024
A00A  c3 01 7e 03 00       ST     [037E], R00
A00F  31 af 0a             JBC    RAF.1, A01C
A012  3f cb 07             JBS    RCB.7, A01C
A015  9b 01 8f 02 9c       CMPB   R9C, [028F]
A01A  d9 16                JH     A032
A01C  71 bf b8             ANDB   RB8, #BF
A01F  91 20 ba             ORB    RBA, #20
A022  20 0e                SJMP   A032
A024  5f 01 80 03 6c 70    MULUB  R70, R6C, [0380]
A02A  08 02 70             SHR    R70, #02
A02D  c3 01 7e 03 70       ST     [037E], R70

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

; Ramp toward D846 using 5888
A4AC  b0 9d 68             LDB    R68, R9D
A4AF  a3 01 38 06 6e       LD     R6E, [0638]
A4B4  69 02 00 6e          SUB    R6E, #0002
A4B8  ef c5 ae             LCALL  5380
A4BB  a3 01 38 06 6e       LD     R6E, [0638]
A4C0  ef 63 b0             LCALL  5526
A4C3  b0 6c 75             LDB    R75, R6C
A4C6  11 74                CLRB   R74
A4C8  3b c0 2d             JBS    RC0.3, A4F8
A4CB  a0 74 76             LD     R76, R74
A4CE  ef b7 b3             LCALL  5888
A4D1  88 76 74             CMP    R74, R76
A4D4  d9 22                JH     A4F8
A4D6  a0 76 74             LD     R74, R76
; Overrun requests stage six and clears six pairs of trims
A4D9  91 08 c0             ORB    RC0, #08
A4DC  ef c8 0b             LCALL  B0A7
A4DF  71 bf a4             ANDB   RA4, #BF
A4E2  b1 06 68             LDB    R68, #06
A4E5  01 6a                CLR    R6A
A4E7  c3 6b f2 02 1a       ST     [R6A+2F2], R1A
A4EC  c3 6b 4e 02 1a       ST     [R6A+24E], R1A
A4F1  65 02 00 6a          ADD    R6A, #0002
A4F5  e0 68 ef             DJNZ   R68, A4E7
A4F8  c3 01 e8 02 74       ST     [02E8], R74
A4FD  33 c0 50             JBC    RC0.3, A550
A500  a3 01 aa 03 68       LD     R68, [03AA]
A505  8b 87 3e 00 68       CMP    R68, [R86+3E]
A50A  db 44                JC     A550
A50C  b3 01 b1 03 6e       LDB    R6E, [03B1]
A511  33 b6 0b             JBC    RB6.3, A51F
A514  07 68                INC    R68
A516  8b 87 3e 00 68       CMP    R68, [R86+3E]
A51B  db 29                JC     A546
A51D  17 6e                INCB   R6E
A51F  07 68                INC    R68
A521  8b 87 3e 00 68       CMP    R68, [R86+3E]
A526  db 1e                JC     A546
A528  17 6e                INCB   R6E
A52A  99 06 6e             CMPB   R6E, #06
A52D  d3 17                JNC    A546
A52F  11 6e                CLRB   R6E
A531  af 85 9c 00 6a       LDBZE  R6A, [R84+9C]
A536  67 01 ae 03 6a       ADD    R6A, [03AE]
A53B  d3 04                JNC    A541
A53D  a1 ff ff 6a          LD     R6A, #FFFF
A541  c3 01 ae 03 6a       ST     [03AE], R6A
A546  c3 01 aa 03 68       ST     [03AA], R68
A54B  c7 01 b1 03 6e       STB    [03B1], R6E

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
A6F5  a3 01 5c 06 6e       LD     R6E, [065C]
A6FA  ef 54 ae             LCALL  5551
A6FD  c7 01 1a 03 6c       STB    [031A], R6C
; DA0E start pulse base to 0378
A702  a3 01 66 06 6e       LD     R6E, [0666]
A707  ef 81 ae             LCALL  558B
A70A  c3 01 78 03 6c       ST     [0378], R6C
A70F  b3 01 3e 02 68       LDB    R68, [023E]
A714  a3 01 70 06 6e       LD     R6E, [0670]
A719  69 02 00 6e          SUB    R6E, #0002
A71D  ef 60 ac             LCALL  5380
A720  a3 01 70 06 6e       LD     R6E, [0670]
A725  ef fe ad             LCALL  5526
A728  c7 01 e6 02 6c       STB    [02E6], R6C
A72D  a3 01 7c 03 68       LD     R68, [037C]
A732  a3 01 62 06 6e       LD     R6E, [0662]
A737  69 02 00 6e          SUB    R6E, #0002
A73B  ef b5 ac             LCALL  53F3
A73E  3d b6 0c             JBS    RB6.5, A74D
A741  a3 01 7c 03 72       LD     R72, [037C]
A746  07 72                INC    R72
A748  c3 01 7c 03 72       ST     [037C], R72
A74D  b3 01 3e 02 68       LDB    R68, [023E]
A752  a3 01 62 06 6e       LD     R6E, [0662]
A757  69 04 00 6e          SUB    R6E, #0004
A75B  ef 5b ac             LCALL  53B9
A75E  a3 01 62 06 6e       LD     R6E, [0662]
A763  ef eb ad             LCALL  5551
A766  c7 01 7a 03 6c       STB    [037A], R6C
A76B  34 ba 1b             JBC    RBA.4, A789
A76E  b3 01 3e 02 68       LDB    R68, [023E]
A773  a3 01 68 06 6e       LD     R6E, [0668]
A778  69 02 00 6e          SUB    R6E, #0002
A77C  ef 01 ac             LCALL  5380
A77F  a3 01 68 06 6e       LD     R6E, [0668]
A784  ef 9f ad             LCALL  5526
A787  20 03                SJMP   A78C
A789  b1 ff 6c             LDB    R6C, #FF
A78C  5f 01 7a 03 6c 70    MULUB  R70, R6C, [037A]
A792  6f 01 78 03 70       MULU   R70, [0378]
A797  c3 01 4c 03 72       ST     [034C], R72

; Intake temperature ADC high byte from 0511
A79F  b3 01 11 05 69       LDB    R69, [0511]
A7A4  11 6e                CLRB   R6E
A7A6  b3 01 4b 0c 6a       LDB    R6A, [0C4B]
A7AB  9b 85 8e 00 69       CMPB   R69, [R84+8E]
A7B0  d3 30                JNC    A7E2
A7B2  9b 85 8f 00 69       CMPB   R69, [R84+8F]
A7B7  d9 33                JH     A7EC
A7B9  31 b6 1f             JBC    RB6.1, A7DB
A7BC  3e 6a 3d             JBS    R6A.6, A7FC
A7BF  3c c6 16             JBS    RC6.4, A7D8
A7C2  5b 01 3d 02 69 6c    SUBB   R6C, R69, [023D]
A7C8  db 02                JC     A7CC
A7CA  13 6c                NEGB   R6C
A7CC  9b 85 8d 00 6c       CMPB   R6C, [R84+8D]
A7D1  d3 08                JNC    A7DB
A7D3  91 10 c6             ORB    RC6, #10
A7D6  20 24                SJMP   A7FC
A7D8  71 ef c6             ANDB   RC6, #EF
A7DB  c7 01 3d 02 69       STB    [023D], R69
A7E0  20 1a                SJMP   A7FC
A7E2  39 b6 02             JBS    RB6.1, A7E7
A7E5  20 88                SJMP   A86F
A7E7  b1 01 6e             LDB    R6E, #01
A7EA  20 10                SJMP   A7FC
A7EC  38 c6 0a             JBS    RC6.0, A7F9
A7EF  3e 6a 62             JBS    R6A.6, A854
A7F2  c7 01 3d 02 69       STB    [023D], R69
A7F7  20 80                SJMP   A879
A7F9  b1 02 6e             LDB    R6E, #02
A7FC  b3 01 fb 06 6c       LDB    R6C, [06FB]
A801  98 00 6e             CMPB   R6E, R00
A804  d7 13                JNE    A819
A806  98 00 6c             CMPB   R6C, R00
A809  df 03                JE     A80E
A80B  e0 6c 3e             DJNZ   R6C, A84C
A80E  36 6a 3b             JBC    R6A.6, A84C
A811  71 bf 6a             ANDB   R6A, #BF
A814  91 80 6a             ORB    R6A, #80
A817  20 2e                SJMP   A847
A819  36 6a 07             JBC    R6A.6, A823
A81C  9b 85 8a 00 6c       CMPB   R6C, [R84+8A]
A821  db 2e                JC     A851
A823  b3 01 9d 00 68       LDB    R68, [009D]
A828  b3 01 13 05 69       LDB    R69, [0513]
A82D  b3 85 89 00 70       LDB    R70, [R84+89]
A832  b3 85 8a 00 71       LDB    R71, [R84+8A]
A837  b1 55 6b             LDB    R6B, #55
A83A  b1 00 6d             LDB    R6D, #00
A83D  b1 01 6f             LDB    R6F, #01
A840  a1 4a 0c 72          LD     R72, #0C4A
A844  ef 02 ae             LCALL  5649
A847  c7 01 4b 0c 6a       STB    [0C4B], R6A
A84C  c7 01 fb 06 6c       STB    [06FB], R6C
A851  36 6a 25             JBC    R6A.6, A879
A854  b3 01 50 0c 6b       LDB    R6B, [0C50]
A859  3e 6b 13             JBS    R6B.6, A86F
A85C  b3 01 3e 02 6d       LDB    R6D, [023E]
A861  9b 85 a4 00 6d       CMPB   R6D, [R84+A4]
A866  d3 07                JNC    A86F
A868  b3 85 8c 00 69       LDB    R69, [R84+8C]
A86D  20 05                SJMP   A874
A86F  b3 85 8b 00 69       LDB    R69, [R84+8B]
A874  c7 01 3d 02 69       STB    [023D], R69
A879  b3 01 3d 02 68       LDB    R68, [023D]
A87E  a3 01 e6 05 6e       LD     R6E, [05E6]
A883  69 02 00 6e          SUB    R6E, #0002
A887  ef f6 aa             LCALL  5380
A88A  a3 01 e6 05 6e       LD     R6E, [05E6]
A88F  ef 94 ac             LCALL  5526
A892  c7 01 a1 02 6c       STB    [02A1], R6C
A897  a3 01 ee 05 6e       LD     R6E, [05EE]
A89C  ef 87 ac             LCALL  5526
A89F  ac 6c 6c             LDBZE  R6C, R6C

; Combined request diverts execution to AD8E
A8BB  9b 01 b9 03 00       CMPB   R00, [03B9]
A8C0  df 03                JE     A8C5
A8C2  e7 c9 04             LJMP   AD8E
A8C5  b3 01 3e 02 68       LDB    R68, [023E]
A8CA  9b 85 b0 00 68       CMPB   R68, [R84+B0]
A8CF  d3 03                JNC    A8D4
A8D1  e7 ba 04             LJMP   AD8E
A8D4  41 c1 04 b8 68       AND    R68, RB8, #04C1
A8D9  df 03                JE     A8DE
A8DB  e7 b0 04             LJMP   AD8E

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
; Set RC8.2, distinct from the RC0.3 path
B0E4  91 04 c8             ORB    RC8, #04
B0E7  c4 0f c8             STB    R0F, RC8
B0EA  20 09                SJMP   B0F5
; Overrun forces stage 6 with RC8.2 cleared
B0EC  b1 06 6c             LDB    R6C, #06
B0EF  71 fb c8             ANDB   RC8, #FB
B0F2  c4 0f c8             STB    R0F, RC8
; Store combined stage, then retry write to 01D3 until acknowledged
B0F5  c7 01 b9 03 6c       STB    [03B9], R6C
B0FA  b0 6c 68             LDB    R68, R6C
B0FD  c7 01 d3 01 68       STB    [01D3], R68
B102  36 10 f8             JBC    R10.6, B0FD
B105  f0                   RET
; Coolant ADC high byte from 0513
B106  b3 01 13 05 69       LDB    R69, [0513]
B10B  11 6e                CLRB   R6E
B10D  b3 01 50 0c 6a       LDB    R6A, [0C50]
B112  9b 85 ac 00 69       CMPB   R69, [R84+AC]
B117  d3 34                JNC    B14D
B119  9b 85 ad 00 69       CMPB   R69, [R84+AD]
B11E  d9 32                JH     B152
B120  39 b6 02             JBS    RB6.1, B125
B123  20 6d                SJMP   B192
B125  36 6a 02             JBC    R6A.6, B12A
B128  20 6d                SJMP   B197
B12A  3d c6 16             JBS    RC6.5, B143
B12D  5b 01 3e 02 69 6c    SUBB   R6C, R69, [023E]
B133  db 02                JC     B137
B135  13 6c                NEGB   R6C
B137  9b 85 ab 00 6c       CMPB   R6C, [R84+AB]
B13C  d3 54                JNC    B192
B13E  91 20 c6             ORB    RC6, #20
B141  20 54                SJMP   B197
B143  71 df c6             ANDB   RC6, #DF
B146  c7 01 3e 02 69       STB    [023E], R69
B14B  20 4a                SJMP   B197
B14D  b1 01 6e             LDB    R6E, #01
B150  20 1d                SJMP   B16F
B152  b3 01 4b 0c 6c       LDB    R6C, [0C4B]
B157  3e 6c 12             JBS    R6C.6, B16C
B15A  b3 01 3d 02 6d       LDB    R6D, [023D]
B15F  9b 85 91 00 6d       CMPB   R6D, [R84+91]
B164  d1 06                JNH    B16C
B166  3e 6a 03             JBS    R6A.6, B16C
B169  30 c6 26             JBC    RC6.0, B192
B16C  b1 02 6e             LDB    R6E, #02
B16F  39 b6 25             JBS    RB6.1, B197
B172  b3 01 4b 0c 6c       LDB    R6C, [0C4B]
B177  3e 6c 13             JBS    R6C.6, B18D
B17A  b3 01 3d 02 6d       LDB    R6D, [023D]
B17F  9b 85 88 00 6d       CMPB   R6D, [R84+88]
B184  d1 07                JNH    B18D
B186  b3 85 a8 00 69       LDB    R69, [R84+A8]
B18B  20 05                SJMP   B192
B18D  b3 85 a9 00 69       LDB    R69, [R84+A9]
B192  c7 01 3e 02 69       STB    [023E], R69
B197  b3 01 fc 06 6c       LDB    R6C, [06FC]
B19C  98 00 6e             CMPB   R6E, R00
B19F  d7 13                JNE    B1B4
B1A1  98 00 6c             CMPB   R6C, R00
B1A4  df 03                JE     B1A9
B1A6  e0 6c 3e             DJNZ   R6C, B1E7
B1A9  36 6a 3b             JBC    R6A.6, B1E7
B1AC  71 bf 6a             ANDB   R6A, #BF
B1AF  91 80 6a             ORB    R6A, #80
B1B2  20 2e                SJMP   B1E2
B1B4  36 6a 07             JBC    R6A.6, B1BE
B1B7  9b 85 a6 00 6c       CMPB   R6C, [R84+A6]
B1BC  db 2e                JC     B1EC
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
; CEF4 gates comparison. CEE5 through CEE7 enable a learning path.
B228  b3 01 3e 02 68       LDB    R68, [023E]
B22D  9b 85 ae 00 68       CMPB   R68, [R84+AE]
B232  d3 05                JNC    B239
B234  71 f7 a8             ANDB   RA8, #F7
B237  20 03                SJMP   B23C
B239  91 08 a8             ORB    RA8, #08
B23C  9b 85 a1 00 68       CMPB   R68, [R84+A1]
B241  d9 0c                JH     B24F
B243  9b 85 9f 00 68       CMPB   R68, [R84+9F]
B248  d3 05                JNC    B24F
B24A  91 10 a8             ORB    RA8, #10
B24D  20 03                SJMP   B252
B24F  71 ef a8             ANDB   RA8, #EF
B252  b3 01 4b 0c 69       LDB    R69, [0C4B]
B257  3e 69 0d             JBS    R69.6, B267
B25A  b3 01 50 0c 69       LDB    R69, [0C50]
B25F  3e 69 05             JBS    R69.6, B267
B262  91 04 a8             ORB    RA8, #04
B265  20 03                SJMP   B26A
B267  71 fb a8             ANDB   RA8, #FB

B411  93 01 82 0c 68       ORB    R68, [0C82]
B416  3e 68 2f             JBS    R68.6, B448
B419  3a c9 2c             JBS    RC9.2, B448
B41C  20 78                SJMP   B496
B41E  5b 85 d2 00 6c 68    SUBB   R68, R6C, [R84+D2]
B424  db 02                JC     B428
B426  11 68                CLRB   R68
B428  9b 01 43 02 68       CMPB   R68, [0243]
B42D  d9 34                JH     B463
B42F  91 02 bc             ORB    RBC, #02
B432  9b 01 43 02 6c       CMPB   R6C, [0243]
B437  d3 02                JNC    B43B
B439  20 6d                SJMP   B4A8
B43B  b3 01 b7 03 68       LDB    R68, [03B7]
B440  98 00 68             CMPB   R68, R00
B443  d7 58                JNE    B49D
B445  38 bc 05             JBS    RBC.0, B44D
B448  91 01 bc             ORB    RBC, #01
B44B  20 49                SJMP   B496
B44D  b3 01 b8 03 6a       LDB    R6A, [03B8]
B452  99 06 6a             CMPB   R6A, #06
B455  db 3f                JC     B496
B457  17 6a                INCB   R6A
B459  c7 01 b8 03 6a       STB    [03B8], R6A
B45E  ef 46 fc             LCALL  B0A7
B461  20 33                SJMP   B496
B463  31 bc 05             JBC    RBC.1, B46B
B466  71 fd bc             ANDB   RBC, #FD
B469  20 0a                SJMP   B475
B46B  b3 01 b7 03 68       LDB    R68, [03B7]
B470  98 00 68             CMPB   R68, R00
B473  d7 28                JNE    B49D
B475  b3 01 b8 03 6a       LDB    R6A, [03B8]
B47A  98 6a 00             CMPB   R00, R6A
B47D  d7 0d                JNE    B48C
B47F  30 bc 05             JBC    RBC.0, B487
B482  71 fe bc             ANDB   RBC, #FE
B485  20 0f                SJMP   B496
B487  71 fb bc             ANDB   RBC, #FB
B48A  20 1c                SJMP   B4A8
B48C  15 6a                DECB   R6A
B48E  c7 01 b8 03 6a       STB    [03B8], R6A
B493  ef 11 fc             LCALL  B0A7
B496  b3 85 d3 00 68       LDB    R68, [R84+D3]
B49B  20 06                SJMP   B4A3
B49D  15 68                DECB   R68
B49F  db 02                JC     B4A3
B4A1  11 68                CLRB   R68
B4A3  c7 01 b7 03 68       STB    [03B7], R68

; Battery sample copied from 01AE via 051E, distinct from ADC channels
B4A9  b3 01 1e 05 69       LDB    R69, [051E]
B4AE  11 68                CLRB   R68
B4B0  11 6e                CLRB   R6E
B4B2  b3 01 55 0c 6a       LDB    R6A, [0C55]
B4B7  9b 85 c0 00 69       CMPB   R69, [R84+C0]
B4BC  d3 0e                JNC    B4CC
B4BE  9b 85 bf 00 69       CMPB   R69, [R84+BF]
B4C3  d9 02                JH     B4C7
B4C5  20 1e                SJMP   B4E5
B4C7  b1 01 6e             LDB    R6E, #01
B4CA  20 0b                SJMP   B4D7
B4CC  99 30 69             CMPB   R69, #30
B4CF  d3 0d                JNC    B4DE
B4D1  31 c6 0a             JBC    RC6.1, B4DE
B4D4  b1 02 6e             LDB    R6E, #02
B4D7  c7 01 3f 02 69       STB    [023F], R69
B4DC  20 1f                SJMP   B4FD
B4DE  c7 01 3f 02 69       STB    [023F], R69
B4E3  20 78                SJMP   B55D
B4E5  5b 01 3f 02 69 6c    SUBB   R6C, R69, [023F]
B4EB  db 02                JC     B4EF
B4ED  13 6c                NEGB   R6C
B4EF  9b 85 be 00 6c       CMPB   R6C, [R84+BE]
B4F4  d3 07                JNC    B4FD
B4F6  c7 01 3f 02 69       STB    [023F], R69
B4FB  20 00                SJMP   B4FD
B4FD  b3 01 fd 06 6c       LDB    R6C, [06FD]
B502  98 00 6e             CMPB   R6E, R00
B505  d7 13                JNE    B51A
B507  98 00 6c             CMPB   R6C, R00
B50A  df 03                JE     B50F
B50C  e0 6c 3e             DJNZ   R6C, B54D
B50F  36 6a 3b             JBC    R6A.6, B54D
B512  71 bf 6a             ANDB   R6A, #BF
B515  91 80 6a             ORB    R6A, #80
B518  20 2e                SJMP   B548
B51A  36 6a 07             JBC    R6A.6, B524
B51D  9b 85 bd 00 6c       CMPB   R6C, [R84+BD]
B522  db 2e                JC     B552
B524  b3 01 9d 00 68       LDB    R68, [009D]
B529  b3 01 13 05 69       LDB    R69, [0513]
B52E  b3 85 bc 00 70       LDB    R70, [R84+BC]
B533  b3 85 bd 00 71       LDB    R71, [R84+BD]
B538  b1 31 6b             LDB    R6B, #31
B53B  b1 00 6d             LDB    R6D, #00
B53E  b1 03 6f             LDB    R6F, #03
B541  a1 54 0c 72          LD     R72, #0C54
B545  ef 01 a1             LCALL  5649
B548  c7 01 55 0c 6a       STB    [0C55], R6A
B54D  c7 01 fd 06 6c       STB    [06FD], R6C
B552  36 6a 05             JBC    R6A.6, B55A
B555  91 80 c5             ORB    RC5, #80
B558  20 03                SJMP   B55D
B55A  71 7f c5             ANDB   RC5, #7F
; Battery sample 023F into D0B8
B55D  b3 01 3f 02 68       LDB    R68, [023F]
B562  a3 01 f4 05 6e       LD     R6E, [05F4]
B567  69 02 00 6e          SUB    R6E, #0002
B56B  ef 12 9e             LCALL  5380
B56E  a3 01 f4 05 6e       LD     R6E, [05F4]
B573  ef b0 9f             LCALL  5526
B576  11 6d                CLRB   R6D
B578  09 03 6c             SHL    R6C, #03
B57B  c3 01 88 03 6c       ST     [0388], R6C
B580  a3 01 f0 05 6e       LD     R6E, [05F0]
B585  ef 9e 9f             LCALL  5526
B588  ac 6c 6c             LDBZE  R6C, R6C
B58B  64 6c 6c             ADD    R6C, R6C
B58E  c3 01 8a 03 6c       ST     [038A], R6C
B593  3f 31 4b             JBS    R31.7, B5E1
B596  9b 85 5a 00 9d       CMPB   R9D, [R84+5A]
B59B  db 1c                JC     B5B9
B59D  30 b1 1c             JBC    RB1.0, B5BC
B5A0  b3 01 ba 03 68       LDB    R68, [03BA]
B5A5  98 68 00             CMPB   R00, R68
B5A8  df 04                JE     B5AE
B5AA  15 68                DECB   R68
B5AC  20 28                SJMP   B5D6
B5AE  3a bb 2c             JBS    RBB.2, B5DD
B5B1  91 04 bb             ORB    RBB, #04
B5B4  ef f0 fa             LCALL  B0A7
B5B7  20 24                SJMP   B5DD
B5B9  91 80 31             ORB    R31, #80
B5BC  32 bb 14             JBC    RBB.2, B5D3
B5BF  71 fb bb             ANDB   RBB, #FB
B5C2  ef e2 fa             LCALL  B0A7
B5C5  30 b8 0b             JBC    RB8.0, B5D3
B5C8  b1 18 68             LDB    R68, #18
B5CB  a3 87 42 00 6a       LD     R6A, [R86+42]
B5D0  ef 05 09             LCALL  BED8
B5D3  b1 03 68             LDB    R68, #03
B5D6  c7 01 ba 03 68       STB    [03BA], R68
B5DB  20 04                SJMP   B5E1
B5DD  11 68                CLRB   R68
B5DF  20 4c                SJMP   B62D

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
; Higher coolant code selects D704 (cooler), otherwise D70E (warmer)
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
; D318 full-load correction using saved speed bracket
B959  34 c2 03             JBC    RC2.4, B95F
B95C  3f b9 2c             JBS    RB9.7, B98B
B95F  af 01 bb 03 7c       LDBZE  R7C, [03BB]
B964  af 01 bc 03 7e       LDBZE  R7E, [03BC]
B969  b3 01 bd 03 80       LDB    R80, [03BD]
B96E  b3 01 be 03 82       LDB    R82, [03BE]
B973  71 02 82             ANDB   R82, #02
B976  a3 01 fe 05 6e       LD     R6E, [05FE]
B97B  ef a8 9b             LCALL  5526
B97E  11 6d                CLRB   R6D
B980  09 04 6c             SHL    R6C, #04
B983  c3 01 94 03 6c       ST     [0394], R6C
B988  e7 07 ed             LJMP   A692
B98B  c3 01 94 03 00       ST     [0394], R00
B990  e7 ff ec             LJMP   A692

BB60  b3 01 3e 02 68       LDB    R68, [023E]
BB65  a3 01 32 06 6e       LD     R6E, [0632]
BB6A  69 02 00 6e          SUB    R6E, #0002
BB6E  ef 0f 98             LCALL  5380
BB71  a3 01 32 06 6e       LD     R6E, [0632]
BB76  ef ad 99             LCALL  5526
BB79  c7 01 8e 03 6c       STB    [038E], R6C
BB7E  a3 01 30 06 6e       LD     R6E, [0630]
BB83  ef a0 99             LCALL  5526
BB86  c7 01 8f 03 6c       STB    [038F], R6C
BB8B  a3 01 2e 06 6e       LD     R6E, [062E]
BB90  ef 93 99             LCALL  5526
BB93  c7 01 90 03 6c       STB    [0390], R6C
BB98  a3 01 26 06 6e       LD     R6E, [0626]
BB9D  ef 9a 99             LCALL  553A
BBA0  c3 01 92 03 6c       ST     [0392], R6C

BC3E  ad 00 76             LDBZE  R76, #00
BC41  ef cc 5f             LCALL  1C10
; Fetch battery code from shared memory
BC44  b3 01 ae 01 68       LDB    R68, [01AE]
BC49  36 10 f8             JBC    R10.6, BC44
BC4C  c7 01 1e 05 68       STB    [051E], R68
BC51  99 30 68             CMPB   R68, #30
BC54  db 05                JC     BC5B
BC56  91 01 b6             ORB    RB6, #01
BC59  20 03                SJMP   BC5E
BC5B  71 fe b6             ANDB   RB6, #FE

C017  38 b8 14             JBS    RB8.0, C02E
C01A  38 b6 11             JBS    RB6.0, C02E
C01D  38 bb 02             JBS    RBB.0, C022
C020  26 6d                SJMP   BE8F
; Additional path sets RC8.2 at combined stage 6
C022  b3 01 b9 03 68       LDB    R68, [03B9]
C027  99 06 68             CMPB   R68, #06
C02A  db 02                JC     C02E
C02C  26 61                SJMP   BE8F
C02E  91 04 c8             ORB    RC8, #04
C031  c4 0f c8             STB    R0F, RC8
C034  26 59                SJMP   BE8F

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
C3AA  b3 01 3d 02 68       LDB    R68, [023D]
C3AF  a3 01 10 06 6e       LD     R6E, [0610]
C3B4  69 02 00 6e          SUB    R6E, #0002
C3B8  ef b8 90             LCALL  5473
C3BB  b0 a1 68             LDB    R68, RA1
C3BE  a3 01 10 06 6e       LD     R6E, [0610]
C3C3  69 04 00 6e          SUB    R6E, #0004
C3C7  ef c3 90             LCALL  548D
C3CA  a3 01 10 06 6e       LD     R6E, [0610]
C3CF  ef 10 92             LCALL  55E2
C3D2  c7 01 ee 02 6c       STB    [02EE], R6C
C3D7  b0 9d 68             LDB    R68, R9D
C3DA  a3 01 0e 06 6e       LD     R6E, [060E]
C3DF  69 02 00 6e          SUB    R6E, #0002
C3E3  ef 8d 90             LCALL  5473
C3E6  b0 a1 68             LDB    R68, RA1
C3E9  a3 01 0e 06 6e       LD     R6E, [060E]
C3EE  69 04 00 6e          SUB    R6E, #0004
C3F2  ef 98 90             LCALL  548D
C3F5  a3 01 0e 06 6e       LD     R6E, [060E]
C3FA  ef e5 91             LCALL  55E2
C3FD  c7 01 f0 02 6c       STB    [02F0], R6C
C402  e7 8d e2             LJMP   A692
C405  39 c2 02             JBS    RC2.1, C40A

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
