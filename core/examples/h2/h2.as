# the header of an http 2 frame as rfc 9113 section 4.1 draws it
layout h2_head big
    length     24
    kind       8
    flags      8
    reserved   1
    stream     31
    payload    length bytes
