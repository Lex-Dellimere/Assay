pick1(d, c, k) =
    where len(d) <= 64 bytes
    where 0 <= c and c <= 100000
    where k > -1 and k < 2147483648
    table (k - len(d) / ((c wrap 12) | 1)) > (100 + (k wrap 23)) & (100 wrap 40)
        yes -> nothing
        otherwise -> return ((k - c) wrap 17) / ((k clamp 0..0x5) & 8388607 + 1)
    table
        ~(k wrap 40) >= -3060 or ((k - c wrap 9) mod (c + 1) < 0x3f or -k wrap 62 > 0x1) ->
            table ((k wrap 28) + (k wrap 24)) << (c / ((k & 268435455) + 1) clamp 0..2)
                0..0b11100101110000011011100001011 ->
                    table k <= 1000
                        yes -> return (-0x8000_0000 clamp 0x1..0x1_0000) * -k
                        otherwise -> nothing
                481834764..1073741823 -> nothing
                1073741824..1140850680 -> return len(d) ^ k + -0x7fff_ffff
                otherwise -> return (c + (k wrap 26)) mod (len(d) + 1)
        ((len(d) + (2147483648 wrap 25)) clamp 0..250) * (c + (k wrap 22)) /= -0x8000_0000 and (0x80000000 & k - 2147483648 & c >= -1073741825) ->
            table -2147483647 + 54510316 clamp -0x64..-100
                otherwise -> nothing
        - -k = 2147483647 -> return k
        otherwise ->
            table ~c wrap 16 > k
                yes -> b1 = - -k
                otherwise -> b1 = 0b1111111111111111111111111111111 clamp 0x1..65536
    a3 = 2
    for i2 in -0x2..0
        a3 = a3 + 387886103
    x4 = 0x41
    x5 = a3 clamp -1048576..-0xfffff
    t8 = table x4 wrap 61
        0b0..4294967295 ->
            r6 = c
            -x4 wrap 2
        4294967296..0x7ffffffffffffff ->
            r7 = ~len(d) clamp 0xa..0b1101110
            c
        576460752303423488..2305843009213693951 -> (0b111 * -32098418) wrap 1
        otherwise -> k - c << (0x1_0000 clamp 0..14)
    a10 = 0
    for p9 in d by 2 big
        a10 = (a10 wrap 26) + len(d) * -0x7c8 wrap 62
    -(-4095 + -1260)

sum2(d) =
    where len(d) <= 1500 bytes
    a12 = 0x0
    for i11 in 0b10..2
        a12 = (a12 wrap 23) + (0b1 + 1) wrap 32
    x13 = (a12 clamp 0..1073741824) & (a12 wrap 27)
    a15 = -1
    for p14 in d by 8
        x13 = x13 + (p14 wrap 8)
        table x13 wrap 31 >= -0x59_f534 and -(p14 >> 0) <= 12622
            yes -> a15 = a15 + (0b1000 - 0x10 + 0x10 mod (p14 + 1))
            no -> nothing
    ((a15 clamp -100..0b10000000000000000000000000000000) clamp 0..8) mod (a15 * 5 clamp 1..1048576)

step3(y) =
    where 16 <= y and y <= 35
    f16 = y & 32 + (y clamp -0b1..0b1111111111111110) > (y >> 0b100001 & 15) and (~2147483647 wrap 24) * (0xf - y) > y and not (y ^ y) << ((0xe - y) & 15) > y clamp -1048576..0b10000000000000000000000000000000
    t18 = table y
        0b10000..16 ->
            r17 = y wrap 1 clamp -100..-100
            r17 & -r17
        17..35 -> (y wrap 31) clamp 0..0x64
        otherwise -> y mod (4095 << 0b1100)
    t18 = ~y
    a20 = 1
    a21 = 0b0
    for i19 in 0x1..13
        x22 = (65536 - 0b10000000000000000000000000000000) & (0b1000000000000 clamp 255..0x100fe)
        a20 = a20 + (0b1100100 + -x22)
        a21 = a21 + (y wrap 31 wrap 12)
    x23 = 255
    table (0x1000 << (-y clamp 0..19) = 0x80000000 or (a21 clamp -100..0x9b) mod (y & a20 & 255 + 1) = y + y & 3188300)
        no ->
            table
                a21 + t18 wrap 32 > a20 << (t18 wrap 4) + (256 >> (a21 & 31)) and (-0b111111111111 + a20 wrap 40) < a21 * (y - 2147483647 wrap 11) or (t18 > a20 or -(a20 >> (a21 clamp 0..62)) = t18) -> (-0 clamp 0b0..65535)
                x23 clamp 0x0..0b11111111 >= 0 -> 134217728
                -256 < -(x23 + x23) -> (15991434 wrap 3) & (0x5d2d_79c7 wrap 32)
                otherwise -> x23 + y clamp -0x5..65530
        otherwise -> ~a21 wrap 1

blob1 = "xy0,8c+ a1-cc_;.b,;!ya z?c91::1"
blob2 = hex "ff ff 01 00 80 01 d1 0a 7f 1a 80 01 7f ff 01 80 80 64 ff 7f 80 80 00 00 ff 01 ff 80 3e 0d 80 80 01 00 80 ff 80 80 80"
blob3 = hex "7f 00 00 7f 7f ff 7f 01 ff 01 01 f1 ff 01 80 e3 7f 3b ff 00 80 01 3a ff 00 d0 80 01 00 01 2a ff df 01 7f ff 77 8d 80 00 7f 7f 01 00 80 7f 00 80 44 7f 7f 80 00 01 7f 01 98 ff ff a4 ff 01 01 00"
check (sum2("?b+_!0. ??1a++8,y8c,!1.a-ya? a,9! xa-ay,-cy,cc c!9;zx_!_;? ;:xc90;z,y-_0 y_:y-b,;y8a1908ab-.!,x9y8_._+;++!!?aab,z?!11;_!.z!!y.z.aa88xb0y.!.++!b+9, :b;8., yb19czc8:yy1z.x:8a!::1 _.9+_c;yb1a!-91:+-;+x; ?0!8+8:.-8aa,-b0+.1x9_?._ 98!8,!,zyy!11-0,;.9.!! ca?,;?yz?z:ab,1!a8+ay_a!:90:8;!8?a,a:: b:+zy8 9;ba!;?z?-;9,.z,91yaz_9-:b8__1;caxa9,10;_ ;z,ya;?.1-cy:818 :189?,zz?.?-8_.0,9!_:?9-11x. .:;+,y- !:;:_a_1!z+:;-_z0cy +.  1;:9.!b8;x1 .:8a:1b,bb1cy-z; 0c9-+z.,zx0!!9,_.y.x yaa.++0_y :0?8-.0+;z,.+:8c9,_:y+8-_by;.z-.._z;--c;b-:!y0a:;y1yb+.99y-.ba_b. x.+0x+8x;c,.?:8,c8!-z8c8.80z:?-;xc,,:_+zx_!c:z+8_y;91:za+xb_--x?y9_++cz8c_.b;y.80yyy?c--;;00-?ab,8ay?-:x,-0,;!-b0yb a8?.ax_z!c_ x09,a89bza0x::,ac.9:cayc? xc_?yyc.:...;z!  +-z9!x;y:+-1x+-;y9+ya!1x:!+a:ay+:c10,_8!b0!c9.819+119c0c+8?yca y-y:axz0xy?y9x_.y;__ xy0b-1;_;:yb_1c0:!z!;y0?1+ 9a_yx!1+yb?.cab_,+,b:abz;;9zc +1?-baya+:1; 0z9+azx 0b;9.;!_8; 0a-98;y.+8baz  x1a_!,y!0;a:;!ac8?cc,;-z.b9ab-89.,+!,+a0_9?89;-0az!y+_88. .!0?b+b1.?+c9a!8c-yxa ?y,0,") = 8)
check step3(21) = 134217728
print step3(21), sum2("?b+_!0. ??1a++8,y8c,!1.a-ya? a,9! xa-ay,-cy,cc c!9;zx_!_;? ;:xc90;z,y-_0 y_:y-b,;y8a1908ab-.!,x9y8_._+;++!!?aab,z?!11;_!.z!!y.z.aa88xb0y.!.++!b+9, :b;8., yb19czc8:yy1z.x:8a!::1 _.9+_c;yb1a!-91:+-;+x; ?0!8+8:.-8aa,-b0+.1x9_?._ 98!8,!,zyy!11-0,;.9.!! ca?,;?yz?z:ab,1!a8+ay_a!:90:8;!8?a,a:: b:+zy8 9;ba!;?z?-;9,.z,91yaz_9-:b8__1;caxa9,10;_ ;z,ya;?.1-cy:818 :189?,zz?.?-8_.0,9!_:?9-11x. .:;+,y- !:;:_a_1!z+:;-_z0cy +.  1;:9.!b8;x1 .:8a:1b,bb1cy-z; 0c9-+z.,zx0!!9,_.y.x yaa.++0_y :0?8-.0+;z,.+:8c9,_:y+8-_by;.z-.._z;--c;b-:!y0a:;y1yb+.99y-.ba_b. x.+0x+8x;c,.?:8,c8!-z8c8.80z:?-;xc,,:_+zx_!c:z+8_y;91:za+xb_--x?y9_++cz8c_.b;y.80yyy?c--;;00-?ab,8ay?-:x,-0,;!-b0yb a8?.ax_z!c_ x09,a89bza0x::,ac.9:cayc? xc_?yyc.:...;z!  +-z9!x;y:+-1x+-;y9+ya!1x:!+a:ay+:c10,_8!b0!c9.819+119c0c+8?yca y-y:axz0xy?y9x_.y;__ xy0b-1;_;:yb_1c0:!z!;y0?1+ 9a_yx!1+yb?.cab_,+,b:abz;;9zc +1?-baya+:1; 0z9+azx 0b;9.;!_8; 0a-98;y.+8baz  x1a_!,y!0;a:;!ac8?cc,;-z.b9ab-89.,+!,+a0_9?89;-0az!y+_88. .!0?b+b1.?+c9a!8c-yxa ?y,0,")
print pick1(hex "", 50000, 1073741823)
print step3(16), pick1(blob2, 0, 2147483647)
print pick1(hex "", 21827, 48160415)
print sum2("a;!: b9+-c81b,9,.!bxy!.::y.c.z9?b+;--x+1!?c-+ a;x+!1c; 1x9?19a!?a!,:_.zy+81-8,8 _;?b+ a10 !.9,88:9;-b-8z.bx .!;-9_c.z x-0..??+1.8 bx?8;b_1c;!0x9-a19cy9+,:..cz98c;?a!a, _c,b-b_8.!9!+-,.88az8xz_;+_b91?bx1?xx ;by-!a,!1!?:a!,b8y8y_?-1;.,.-0! 9, 0_;-_9c+?0b.x.-+--abc?!b19?-.b-y:!9:cbby9;, z1 1!+!!-_y8-8c?ba?0-8cbx1,+ :;z0?+:0cbxz-_;:-!x.!zx,x-_ ,?.;8-z-0?z1 :a!?a!?1c:x8?b0  c8ac?:a, :?+.99?9yc_.!-+-?1c,-z+;.bab,:1__a _9b+;z:_!-azx "), sum2(hex "")
print step3(16), sum2(hex "")
print ((-2147483647 >> (0b1010000101100111 clamp 0..31)) + (0x91e2 clamp -1..0x7fff_ffff)) / (((5 clamp -0b1100100..-99) wrap 9) / (~100 clamp 1..255) clamp 1..1000)
print 16 | (0x3_ffff | (16 clamp 0..1))
print step3(25)
print sum2("0")
print step3(34)
print (~-31 / (0b1 + 0x1) < 10 or (3511841 <= 0x3 - 100 wrap 31 or -0x60039ed1a7 = (-181 & 8388607) mod (30307 & -29517077 & 16383 + 1)))
print step3(31), pick1(hex "ff", 0, 1)
print step3(35)
print pick1(blob1, 0, 0)
print pick1(blob3, 100000, 0)
print pick1("b", 0, 2147483646), pick1(hex "01 ff 01 80 ff ff 01 a2 7f 00 7f 7f 00 01 7f 7f 80 80 fb ff 13 01 00 00 ff e1 80 ff 80 ff ff 01 01 00 7f 00 80 01 00 ff 80 ff 00 7f 00 00 01 80 00 80 80 00 00 ff 00 bd ff ff 01 00 36 7f cd 00", 100000, 2147483647)
