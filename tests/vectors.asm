; Instructions with a VEX prefix: AVX, AVX2, FMA, F16C, BMI and the later ones. A few lines for each row of
; AsmTable.vex, with registers, addresses and sizes that vary. (Made with tools/forms.py's operands.)

bits 64
here64:
    vzeroupper
    vzeroall
    vandps xmm1, xmm7, oword [later64]
    vandps xmm4, xmm15
    vaddps xmm1, xmm15, [here64]
    vsubps ymm12, ymm2, [rel here64+4]
    vdivps ymm2, ymm5
    vdivps ymm15, ymm9, yword [rel later64]
    vmaxpd xmm4, xmm0, [rel here64+4]
    vxorpd xmm7, [later64]
    vunpckhpd xmm1, xmm0, [r15+r15+128]
    vhaddpd ymm9, ymm5, [r15+r8*4]
    vxorpd ymm0, yword [rbx]
    vxorpd ymm9, ymm7, ymm12
    vaddsubps xmm13, xmm0, [later64]
    vhsubps xmm15, xmm1
    vhsubps xmm4, xmm1, xmm7
    vhaddps ymm5, ymm5, ymm2
    vhaddps ymm7, yword [r12]
    vaddsubps ymm7, ymm5, yword [rel later64]
    vsubss xmm13, xmm13, xmm4
    vrcpss xmm8, [rbp+later64]
    vmaxss xmm13, xmm13, [r8+rbx*8+5]
    vdivsd xmm0, xmm13, [r15-128]
    vsubsd xmm8, qword [rax+r15*2]
    vminsd xmm13, xmm13, xmm7
    vpunpckhbw xmm8, xmm0, [rel here64+4]
    vpackssdw xmm15, xmm0
    vpackssdw xmm0, xmm8, [rdi+5]
    vpunpcklbw ymm9, ymm7, [rdi+0x1000]
    vpcmpgtb ymm7, ymm9
    vpunpcklqdq ymm5, ymm12, yword [esp-128]
    vpaddw xmm0, xmm13, [rbx]
    vpandn xmm8, [esp+later64]
    vpaddw xmm13, xmm4, xmm8
    vpaddb ymm5, ymm12, yword [rel later64]
    vpaddw ymm12, yword [rel here64+4]
    vpmulhuw ymm15, ymm15, ymm7
    vpmaxuw xmm7, xmm4, xmm7
    vpmaxud xmm8, [r15]
    vpmaxuw xmm1, xmm4, [r8-128]
    vphsubw ymm15, ymm0, [r12+rbx*8+later64]
    vpmaddubsw ymm0, [rcx+rcx*8+128]
    vpminud ymm0, ymm7, ymm12
    vaesenclast xmm4, xmm1, oword [r15]
    vaesdec xmm0, [rbx+later64]
    vpsrlvd xmm7, xmm13, xmm1
    vaesenc ymm0, ymm15, ymm7
    vgf2p8mulb ymm12, ymm12
    vaesdeclast ymm15, ymm2, ymm9
    vpsllvq xmm13, xmm15, xmm4
    vpsrlvq xmm15, xmm0
    vpsrlvq xmm13, xmm1, xmm0
    vpsrlvq ymm9, ymm7, ymm7
    vpsrlvq ymm2, ymm2
    vpsrlvq ymm5, ymm15, ymm7
    vrcpps xmm0, xmm0
    vsqrtps xmm15, xmm0
    vrsqrtps xmm13, xmm15
    vcvtdq2ps ymm0, yword [rdi]
    vcvtdq2ps ymm5, ymm12
    vsqrtps ymm2, [r8+5]
    vsqrtpd xmm8, oword [rcx+r15-128]
    vcvtps2dq xmm13, xmm0
    vsqrtpd xmm7, [r12+rax]
    vcvtps2dq ymm15, yword [rdi+128]
    vsqrtpd ymm9, yword [rbp+later64]
    vcvtps2dq ymm9, ymm5
    vmovsldup xmm15, xmm8
    vmovsldup xmm1, xmm7
    vmovshdup xmm1, xmm1
    vmovshdup ymm5, ymm15
    vmovshdup ymm9, ymm0
    vmovsldup ymm2, ymm7
    vptest xmm15, xmm15
    vpabsb xmm8, xmm8
    vptest xmm1, xmm4
    vtestpd ymm0, ymm7
    vpabsw ymm7, [later64]
    vpabsd ymm7, yword [rel here64+4]
    vaesimc xmm7, xmm4
    vaesimc xmm4, [rsp+0x1000]
    vaesimc xmm8, xmm4
    vcomiss xmm13, xmm1
    vucomiss xmm7, dword [r8]
    vucomiss xmm15, xmm4
    vcomisd xmm15, xmm8
    vucomisd xmm4, [rsp+rcx*4+5]
    vcomisd xmm7, [r15]
    vcvtps2pd xmm0, qword [rcx+rdi*4+later64]
    vcvtps2pd xmm1, xmm7
    vcvtps2pd xmm1, qword [r8d+128]
    vcvtps2pd ymm0, xmm4
    vcvtps2pd ymm7, xmm8
    vcvtps2pd ymm12, [rel here64+4]
    vcvtdq2pd xmm0, xmm1
    vcvtdq2pd xmm8, qword [ebx+128]
    vcvtdq2pd xmm4, xmm0
    vcvtdq2pd ymm0, xmm8
    vcvtdq2pd ymm2, [ecx+0x1000]
    vcvtdq2pd ymm0, xmm7
    vcvtpd2ps xmm4, xmm15
    vcvttpd2dq xmm8, xmm1
    vcvtpd2ps xmm1, xmm13
    vcvtpd2ps xmm1, [rel later64]
    vcvtpd2ps xmm15, ymm15
    vcvtpd2ps xmm4, [r8]
    vcvtpd2dq xmm0, oword [eax+r13d*8+later64]
    vcvtpd2dq xmm1, xmm15
    vcvtpd2dq xmm15, [later64]
    vcvtpd2dq xmm4, ymm12
    vcvtpd2dq xmm15, ymm7
    vcvtpd2dq xmm0, [esp+0x1000]
    vcvtph2ps xmm7, xmm1
    vcvtph2ps xmm4, [r15+rcx+0x1000]
    vcvtph2ps xmm4, xmm7
    vcvtph2ps ymm7, [later64]
    vcvtph2ps ymm2, oword [rax]
    vcvtph2ps ymm12, xmm4
    vcvtps2ph [r8+rdi*4+later64], xmm7, 1
    vcvtps2ph xmm7, xmm0, 0x80
    vcvtps2ph [rcx+rbx*4+5], xmm4, -1
    vcvtps2ph oword [rax+0x1000], ymm15, 0x80
    vcvtps2ph oword [rel here64+4], ymm0, 0x7f
    vcvtps2ph [rcx+r15*4+0x1000], ymm9, 0x80
    vcvtsi2ss xmm15, xmm4, [esp+5]
    vcvtsi2ss xmm7, edi
    vcvtsi2ss xmm13, xmm7, r8d
    vcvtsi2ss xmm7, xmm8, [r8+5]
    vcvtsi2ss xmm4, [r15+rcx+0x1000]
    vcvtsi2ss xmm4, xmm0, rbp
    vcvttss2si eax, dword [edi+5]
    vcvtss2si r8d, [rel later64]
    vcvttss2si r8d, xmm4
    vcvttss2si r8, xmm7
    vcvtss2si r15, xmm0
    vcvttss2si rdi, [later64]
    vcvtsi2sd xmm8, xmm8, r8d
    vcvtsi2sd xmm0, r13d
    vcvtsi2sd xmm0, xmm1, [ebx+5]
    vcvtsi2sd xmm8, xmm15, qword [rbp-128]
    vcvtsi2sd xmm1, [rsp+rbx+0x1000]
    vcvtsi2sd xmm4, xmm8, rbx
    vcvtsd2si ecx, xmm4
    vcvtsd2si eax, qword [rax+r15*8+later64]
    vcvttsd2si edi, xmm4
    vcvtsd2si rax, xmm1
    vcvttsd2si r8, [edi+128]
    vcvtsd2si rbx, qword [r12+later64]
    vcmpps xmm0, xmm1, [rbx+later64], 0x80
    vcmpps xmm13, oword [rsp], 1
    vcmpps xmm8, xmm0, oword [rbp+rcx*4+128], 0x80
    vcmpps ymm15, ymm9, yword [rel here64+4], 0x80
    vcmpps ymm0, [rcx+r12], 0x7f
    vcmpps ymm5, ymm2, [ecx+0x1000], 1
    vcmpfalse_osps xmm4, xmm13, xmm8
    vcmpeqps xmm4, oword [r15+r12+0x1000]
    vcmpneq_usps xmm13, xmm8, xmm15
    vcmpfalse_osps ymm9, ymm9, ymm7
    vcmplt_osps ymm9, ymm15
    vcmpltps ymm2, ymm7, ymm15
    vcmppd xmm4, xmm7, xmm4, -1
    vcmppd xmm4, [rcx+r15*2-128], 5
    vcmppd xmm7, xmm4, oword [r15+rdi+128], 5
    vcmppd ymm5, ymm15, ymm12, 0
    vcmppd ymm5, ymm15, 0x7f
    vcmppd ymm0, ymm12, yword [rbp+r15*4+128], 0x80
    vcmpnge_uspd xmm8, xmm0, xmm7
    vcmpnle_uspd xmm13, xmm8
    vcmpfalse_ospd xmm8, xmm15, [rbp+5]
    vcmpord_spd ymm9, ymm12, yword [r13d]
    vcmpord_spd ymm7, yword [rel later64]
    vcmpnge_uspd ymm15, ymm5, [r13d]
    vcmpss xmm13, xmm7, xmm1, 0x80
    vcmpss xmm7, dword [rel here64+4], 0
    vcmpss xmm15, xmm1, [eax+later64], 0x80
    vcmpge_osss xmm7, xmm0, xmm8
    vcmptruess xmm0, [r12+rcx*2]
    vcmpngtss xmm4, xmm0, xmm0
    vcmptrue_uqss xmm7, xmm0, [here64]
    vcmptrue_usss xmm4, xmm8
    vcmpnge_usss xmm0, xmm15, [rdi+rbp*4-128]
    vcmpsd xmm1, xmm1, xmm13, 255
    vcmpsd xmm4, [rbx+r15*2+later64], 0x7f
    vcmpsd xmm13, xmm4, xmm1, 0x80
    vcmpfalse_oqsd xmm8, xmm15, xmm7
    vcmpnlt_ussd xmm4, [rbp+5]
    vcmpngesd xmm13, xmm4, xmm0
    vshufps xmm13, xmm7, [eax+r13d*4+5], 0x80
    vshufps xmm4, xmm15, 0x80
    vshufps xmm7, xmm13, oword [rax+rbp*8-128], 0x7f
    vshufps ymm7, ymm12, ymm12, -1
    vshufps ymm15, [ebx+later64], 0
    vshufps ymm15, ymm7, ymm2, 0
    vshufpd xmm8, xmm4, xmm0, 1
    vshufpd xmm8, [rsp], 0x80
    vshufpd xmm7, xmm1, xmm4, 1
    vshufpd ymm2, ymm5, [r12+rdi], 255
    vshufpd ymm0, ymm15, 1
    vshufpd ymm5, ymm5, [r8d+eax*4+later64], 0x80
    vdpps xmm13, xmm13, xmm8, -1
    vblendps xmm4, xmm7, 0x80
    vdpps xmm7, xmm7, xmm7, 0
    vblendpd ymm12, ymm7, [here64], 0
    vpblendd ymm9, ymm0, 255
    vdpps ymm5, ymm9, ymm5, 0x7f
    vdppd xmm1, xmm4, xmm0, -1
    vdppd xmm1, xmm13, 0x7f
    vdppd xmm7, xmm1, [rbp+r15*4+0x1000], 5
    vgf2p8affineinvqb xmm15, xmm1, oword [rax+rbp*8+later64], 0x80
    vgf2p8affineinvqb xmm13, [r8+rax*8+5], 1
    vgf2p8affineinvqb xmm1, xmm7, xmm15, -1
    vgf2p8affineinvqb ymm0, ymm12, ymm5, 0
    vgf2p8affineinvqb ymm2, yword [ebx-128], 0x7f
    vgf2p8affineqb ymm12, ymm9, [later64], 0x80
    vpclmulhqlqdq xmm15, xmm1, oword [rsp+0x1000]
    vpclmullqhqdq xmm1, [r8+5]
    vpclmulhqhqdq xmm4, xmm4, xmm4
    vpclmullqlqdq ymm0, ymm9, ymm12
    vpclmulhqhqdq ymm15, ymm2
    vpclmullqhqdq ymm7, ymm0, ymm5
    vroundps xmm7, xmm7, -1
    vroundpd xmm1, [rax+rbp*2+128], 255
    vroundpd xmm8, [r15+5], 255
    vroundpd ymm5, [esp+ebx*8+later64], 255
    vroundpd ymm0, [r15], 5
    vroundps ymm12, [r8+rcx], 255
    vinsertps xmm8, xmm4, xmm1, 0
    vinsertps xmm4, xmm7, -1
    vroundss xmm1, xmm15, [rel here64+4], 255
    vroundsd xmm15, xmm8, xmm8, 0
    vroundsd xmm8, xmm0, -1
    vroundsd xmm7, xmm15, [rax-128], 5
    vpcmpistrm xmm1, [rel here64+4], 255
    vpcmpistrm xmm0, [esp+r8d*8], 1
    vaeskeygenassist xmm15, xmm4, 0x80
    vblendvps xmm7, xmm1, [r15+5], xmm15
    vblendvps xmm0, [rbp+5], xmm4
    vblendvpd xmm15, xmm7, [esp+128], xmm1
    vblendvpd ymm9, ymm0, yword [rcx+later64], ymm15
    vblendvps ymm12, ymm15, ymm9
    vblendvpd ymm9, ymm12, ymm12, ymm9
    vpshufd xmm4, [rcx+rbx*4+128], 0
    vpshufd xmm15, oword [rbp], 0x7f
    vpshufd xmm7, [ecx+edi*4+later64], -1
    vpshufd ymm7, [rel later64], 1
    vpshufd ymm15, ymm12, 255
    vpshufd ymm0, yword [r15+128], 1
    vpshufhw xmm1, [r12+r8*4+128], 1
    vpshufhw xmm1, [rbx+r15*8+0x1000], 1
    vpshufhw xmm7, [rdi], -1
    vpshufhw ymm2, [ebx+5], 255
    vpshufhw ymm15, ymm0, 0
    vpshufhw ymm7, [r12-128], 0
    vpshuflw xmm7, [r15+128], 255
    vpshuflw xmm1, xmm7, 0x7f
    vpshuflw xmm1, xmm4, 0x80
    vpshuflw ymm5, ymm5, 255
    vpshuflw ymm5, ymm9, 0x80
    vpshuflw ymm2, [r8+later64], 5
    vpermilps xmm1, xmm4, [r12+128]
    vpermilps xmm13, xmm0
    vpermilpd xmm13, xmm8, [rbp+128]
    vpermilps ymm15, ymm0, ymm0
    vpermilpd ymm0, ymm9
    vpermilps ymm7, ymm9, yword [rax+5]
    vpermilps xmm15, xmm13, 5
    vpermilps xmm7, [rbx+5], 1
    vpermilpd xmm13, xmm1, 1
    vpermilpd ymm2, yword [eax], 0x80
    vpermilps ymm7, [r12+rax+0x1000], 0
    vpermilps ymm2, ymm5, -1
    vpermps ymm2, ymm12, yword [esp+later64]
    vpermps ymm7, ymm7
    vpermps ymm15, ymm0, ymm9
    vpermq ymm15, ymm9, 5
    vpermpd ymm12, ymm12, 255
    vpermpd ymm9, ymm0, 0
    vperm2f128 ymm5, ymm7, [later64], 1
    vperm2i128 ymm5, [here64], 5
    vperm2i128 ymm7, ymm5, ymm7, 0x80
    vinsertf128 ymm2, ymm12, xmm1, 0x80
    vinserti128 ymm9, xmm4, 0x7f
    vinserti128 ymm9, ymm9, xmm4, 255
    vextracti128 xmm13, ymm9, 0x7f
    vextracti128 oword [ebp+r8d*2+0x1000], ymm7, 255
    vextracti128 xmm0, ymm2, 5
    vbroadcasti128 ymm5, oword [rax+128]
    vbroadcasti128 ymm15, [r12]
    vbroadcastf128 ymm0, oword [rdi+later64]
    vbroadcastss xmm0, dword [edi]
    vbroadcastss xmm1, xmm7
    vbroadcastss xmm7, xmm4
    vbroadcastss ymm15, dword [r8+128]
    vbroadcastss ymm12, xmm0
    vbroadcastss ymm7, [ebp+r8d*8+later64]
    vpbroadcastq xmm0, qword [rax]
    vpbroadcastq xmm8, xmm0
    vpbroadcastq xmm4, [later64]
    vpbroadcastq ymm5, xmm4
    vbroadcastsd ymm5, [ebx+ebp*2+0x1000]
    vpbroadcastq ymm7, [rax]
    vpbroadcastb xmm4, xmm4
    vpbroadcastb xmm0, xmm13
    vpbroadcastb xmm1, xmm0
    vpbroadcastb ymm0, xmm0
    vpbroadcastb ymm2, xmm0
    vpbroadcastb ymm15, xmm1
    vpbroadcastb xmm15, [rcx+128]
    vpbroadcastb xmm8, byte [rbx+later64]
    vpbroadcastb xmm13, [rbp]
    vpbroadcastb ymm5, byte [rax+rbp*4+128]
    vpbroadcastb ymm0, [rsp-128]
    vpbroadcastb ymm5, [here64]
    vpbroadcastw xmm1, word [r12+128]
    vpbroadcastw xmm7, xmm4
    vpbroadcastw xmm7, [rcx+later64]
    vpbroadcastw ymm0, xmm15
    vpbroadcastw ymm7, xmm0
    vpbroadcastw ymm7, [ebx]
    vpmovsxwd xmm15, qword [later64]
    vpmovsxdq xmm0, xmm1
    vpmovzxdq xmm13, xmm1
    vpmovsxwd ymm5, xmm0
    vpmovsxdq ymm9, xmm1
    vpmovsxdq ymm0, [r8+0x1000]
    vpmovzxwq xmm7, xmm8
    vpmovsxwq xmm7, xmm13
    vpmovzxwq xmm8, xmm1
    vpmovsxbd ymm0, xmm13
    vpmovzxbd ymm9, [rcx+r8*4+0x1000]
    vpmovsxbd ymm0, xmm15
    vpmovsxbq xmm8, [rbp]
    vpmovzxbq xmm13, xmm8
    vpmovzxbq xmm8, xmm4
    vpmovsxbq ymm12, dword [eax]
    vpmovsxbq ymm5, xmm13
    vpmovsxbq ymm7, dword [rel later64]
    vpsrld xmm7, xmm1, xmm7
    vpsrad xmm8, xmm0
    vpsrld xmm1, xmm8, xmm1
    vpsllq ymm12, ymm9, xmm8
    vpslld ymm0, xmm7
    vpsraw ymm0, ymm9, xmm15
    vpsrld xmm15, xmm8, 255
    vpsrlq xmm13, 255
    vpsrlq xmm0, xmm1, 5
    vpsrlq ymm15, ymm7, 0x7f
    vpsrld ymm9, -1
    vpsrld ymm15, ymm15, -1
    vpsrad xmm4, xmm0, 5
    vpsrad xmm1, 5
    vpsrad xmm13, xmm0, 0x7f
    vpsraw ymm15, ymm15, 1
    vpsrad ymm5, -1
    vpsrad ymm5, ymm7, 255
    vpsllw xmm15, xmm4, 0
    vpsllq xmm0, 5
    vpsllq xmm13, xmm4, 0
    vpsllw ymm0, ymm7, 255
    vpsllq ymm15, 5
    vpsllq ymm9, ymm2, -1
    vpslldq xmm7, xmm0, 1
    vpslldq xmm0, -1
    vpslldq xmm8, xmm4, 255
    vpslldq ymm7, ymm2, 0x7f
    vpslldq ymm15, 1
    vpsrldq ymm0, ymm12, -1
    vmovaps xmm1, xmm15
    vmovups xmm7, [rel later64]
    vmovups xmm13, [rel here64+4]
    vmovaps ymm15, yword [r8d+r13d*4]
    vmovaps ymm12, yword [rcx+rax*8]
    vmovaps ymm9, ymm9
    vmovups [r8+rbp*4+5], xmm1
    vmovups [ecx+later64], xmm13
    vmovups oword [rbx+rbx], xmm7
    vmovups [later64], ymm2
    vmovups yword [edi], ymm15
    vmovups [rbp], ymm2
    vmovupd xmm1, oword [r8d+128]
    vmovapd xmm8, oword [rbp+rax*2+5]
    vmovupd xmm1, xmm4
    vmovapd ymm12, [rbx+rbp+0x1000]
    vmovupd ymm12, [rax+128]
    vmovapd ymm0, ymm7
    vmovapd oword [rdi+0x1000], xmm0
    vmovapd [rbx], xmm0
    vmovupd oword [r15+rax+0x1000], xmm13
    vmovapd [edi+0x1000], ymm7
    vmovapd yword [rbx+rbx*2], ymm2
    vmovupd [ecx], ymm7
    vmovdqu xmm4, [rsp+rax-128]
    vmovdqu xmm13, [rbp+128]
    vmovdqu xmm13, xmm4
    vmovdqu ymm12, [rsp+r12]
    vmovdqu ymm2, ymm0
    vmovdqu ymm5, yword [rax]
    vmovdqu oword [ebp-128], xmm7
    vmovdqu oword [rax+128], xmm0
    vmovdqu oword [r12+0x1000], xmm13
    vmovdqu [rbx+rbx*2+128], ymm0
    vmovdqu [r13d], ymm2
    vmovdqu [rcx+rbx+128], ymm2
    vmovqqa ymm2, ymm7
    vmovqqa ymm7, yword [rsp-128]
    vmovqqa ymm12, yword [here64]
    vmovqqa yword [r12+r12+later64], ymm9
    vmovqqa yword [edi+0x1000], ymm5
    vmovqqa [rbx+later64], ymm7
    vmovqqu ymm7, ymm9
    vmovqqu ymm15, ymm2
    vmovqqu ymm7, [r12+later64]
    vmovqqu yword [esp+r13d*2], ymm7
    vmovqqu [rel later64], ymm9
    vmovqqu [ebx+eax*2-128], ymm9
    vlddqu xmm1, [rel later64]
    vlddqu xmm4, oword [rel later64]
    vlddqu xmm8, [rel here64+4]
    vlddqu ymm12, [r12+later64]
    vlddqu ymm12, [rbp+0x1000]
    vlddqu ymm2, [rcx]
    vldqqu ymm15, [rdi+128]
    vldqqu ymm15, yword [r15]
    vldqqu ymm12, [edi+5]
    vmovntps oword [rax+rax*4+0x1000], xmm7
    vmovntps [rsp-128], xmm8
    vmovntps [rel later64], xmm13
    vmovntps [rdi+rbp*4+later64], ymm9
    vmovntps [rbx+later64], ymm7
    vmovntps [rcx+r8*4+128], ymm5
    vmovntpd [ebp+5], xmm13
    vmovntpd [rbx+128], xmm0
    vmovntpd [r12-128], xmm1
    vmovntpd [rbx+r8*2], ymm9
    vmovntpd [r15+0x1000], ymm5
    vmovntdq yword [rdi], ymm2
    vmovntqq yword [rdi+rbx+later64], ymm15
    vmovntqq [r8+128], ymm9
    vmovntqq yword [r15+rcx*8+5], ymm2
    vmovntdqa xmm0, [rcx+128]
    vmovntdqa xmm13, oword [r8d]
    vmovntdqa xmm8, oword [r15+rax*8+5]
    vmovntdqa ymm0, yword [later64]
    vmovntdqa ymm5, [ecx+0x1000]
    vmovntdqa ymm15, yword [r12+128]
    vmovddup xmm0, [r12+later64]
    vmovddup xmm4, qword [ecx+ecx*2+5]
    vmovddup xmm0, qword [rbx]
    vmovddup ymm9, [r8]
    vmovddup ymm5, yword [r12+rbp*4+128]
    vmovddup ymm0, [here64]
    vmovss xmm7, xmm15, xmm15
    vmovss xmm1, xmm7
    vmovss xmm0, xmm7, xmm7
    vmovss xmm13, dword [rbp+rbp*8]
    vmovss xmm13, dword [r8+rdi*4+5]
    vmovss xmm1, [ecx+later64]
    vmovss [r12-128], xmm7
    vmovss [rbp+rax*2+128], xmm13
    vmovss [r8], xmm4
    vmovsd xmm7, xmm4, xmm1
    vmovsd xmm4, xmm15
    vmovsd xmm0, xmm15, xmm8
    vmovsd xmm1, [rbx]
    vmovsd xmm13, [rcx+5]
    vmovsd xmm4, qword [rbx+rbx+later64]
    vmovsd qword [here64], xmm7
    vmovsd qword [rbx+later64], xmm15
    vmovsd [r8+rax*2], xmm8
    vmovhlps xmm1, xmm0, xmm15
    vmovhlps xmm4, xmm1
    vmovlhps xmm0, xmm13, xmm0
    vmovhps xmm8, xmm13, [rbx]
    vmovlps xmm8, [here64]
    vmovlps xmm4, xmm1, qword [rbx+rax+5]
    vmovlps qword [rbx+5], xmm4
    vmovhps [ecx+r8d*2-128], xmm13
    vmovlps [r8], xmm7
    vmovlpd xmm13, xmm13, [r12]
    vmovhpd xmm13, [edi+ebp*8]
    vmovlpd xmm0, xmm4, qword [rcx+5]
    vmovlpd [edi+ebx+128], xmm1
    vmovlpd [rbp+0x1000], xmm0
    vmovlpd qword [r8+rax-128], xmm13
    vmovd xmm8, ebp
    vmovd xmm8, r8d
    vmovd xmm13, dword [rdi+rax*2]
    vmovd dword [r12+rbx*4], xmm7
    vmovd ebp, xmm7
    vmovd dword [rel later64], xmm15
    vmovq xmm4, [eax]
    vmovq xmm0, xmm7
    vmovq xmm0, xmm4
    vmovq [rbp+r15*8+0x1000], xmm15
    vmovq [r8+r8*8-128], xmm4
    vmovq qword [rdi], xmm8
    vmovq xmm7, rbx
    vmovq xmm1, [rbx+later64]
    vmovq xmm13, [rdi-128]
    vmovq qword [rcx-128], xmm13
    vmovq rbx, xmm4
    vmovq rsp, xmm13
    vmovmskps ecx, xmm4
    vmovmskps r13d, xmm1
    vmovmskps edi, xmm4
    vmovmskps ebx, ymm12
    vmovmskps r13d, ymm12
    vmovmskps edi, ymm5
    vmovmskps rax, xmm1
    vmovmskps r15, xmm13
    vmovmskps rsp, xmm7
    vmovmskps rsp, ymm0
    vmovmskps rsp, ymm12
    vmovmskps rdi, ymm7
    vmovmskpd eax, xmm7
    vmovmskpd ebx, xmm0
    vmovmskpd ecx, xmm8
    vmovmskpd esp, ymm7
    vmovmskpd ebp, ymm0
    vmovmskpd ebp, ymm12
    vmovmskpd rcx, xmm7
    vmovmskpd r15, xmm0
    vmovmskpd rsp, xmm13
    vmovmskpd rbx, ymm15
    vmovmskpd rdi, ymm12
    vmovmskpd rsp, ymm5
    vpmovmskb r13d, xmm7
    vpmovmskb ebp, xmm4
    vpmovmskb ebp, xmm13
    vpmovmskb ebx, ymm12
    vpmovmskb ebx, ymm5
    vpmovmskb ecx, ymm0
    vpmovmskb r15, xmm7
    vpmovmskb rbp, xmm15
    vpmovmskb rbx, xmm13
    vpmovmskb rax, ymm12
    vpmovmskb r8, ymm9
    vpmovmskb r8, ymm7
    vmaskmovdqu xmm0, xmm1
    vmaskmovdqu xmm13, xmm4
    vmaskmovdqu xmm4, xmm8
    vmaskmovpd xmm8, xmm1, oword [r15]
    vmaskmovps xmm13, xmm1, [rsp+0x1000]
    vmaskmovps xmm1, xmm4, [rel here64+4]
    vmaskmovpd ymm5, ymm7, yword [r15+128]
    vmaskmovpd ymm15, ymm12, [ecx+r8d*2+later64]
    vmaskmovpd ymm2, ymm0, [here64]
    vmaskmovps [rel later64], xmm4, xmm1
    vmaskmovpd [rbx+128], xmm4, xmm0
    vmaskmovpd [here64], xmm13, xmm15
    vpmaskmovd yword [r8+rdi], ymm15, ymm2
    vpmaskmovd [rdi+r12*4], ymm12, ymm7
    vmaskmovps [edi], ymm15, ymm0
    vpmaskmovd xmm8, xmm4, [here64]
    vpmaskmovd xmm4, [rbx]
    vpmaskmovd xmm4, xmm13, [here64]
    vpmaskmovd ymm5, ymm0, [rax+r8]
    vpmaskmovd ymm7, [rbx]
    vpmaskmovd ymm9, ymm12, [edi+0x1000]
    vpmaskmovq xmm1, xmm13, [rel later64]
    vpmaskmovq xmm8, [rax]
    vpmaskmovq xmm0, xmm4, oword [rbx+rcx*4-128]
    vpmaskmovq ymm7, ymm7, [rcx+later64]
    vpmaskmovq ymm15, [rcx+rbp*8]
    vpmaskmovq ymm9, ymm5, yword [r8]
    vpmaskmovq [r15+r8*8+128], xmm7, xmm7
    vpmaskmovq [rel later64], xmm4, xmm8
    vpmaskmovq [later64], xmm4, xmm1
    vpmaskmovq [ecx], ymm9, ymm2
    vpmaskmovq yword [r12+rax*8+later64], ymm0, ymm9
    vpmaskmovq [r8+rax*2-128], ymm9, ymm0
    vpextrb ebx, xmm4, 0x7f
    vpextrb r13d, xmm4, 5
    vpextrb edi, xmm4, 5
    vpextrb r8, xmm1, 0x80
    vpextrb r12, xmm4, 5
    vpextrb rax, xmm8, -1
    vpextrw esp, xmm13, 1
    vpextrw edi, xmm15, 0
    vpextrw eax, xmm13, -1
    vpextrw rbx, xmm0, 0x80
    vpextrw rcx, xmm15, 0x7f
    vpextrw r15, xmm13, 0x7f
    vpextrw word [here64], xmm1, 1
    vpextrw [r15], xmm13, 0
    vpextrw word [here64], xmm7, 1
    vpextrd ebp, xmm13, 0x7f
    vpextrd esp, xmm13, 0x80
    vextractps eax, xmm4, 0x7f
    vpextrd r15, xmm0, -1
    vpextrd rsp, xmm8, 1
    vpextrd rcx, xmm13, 0x7f
    vpextrq qword [later64], xmm15, 0x7f
    vpextrq [rbp+r15*8+0x1000], xmm15, -1
    vpextrq [later64], xmm13, 0
    vpinsrb xmm15, xmm0, bl, 0x7f
    vpinsrb xmm4, [rdi], 5
    vpinsrb xmm13, xmm7, r13b, 1
    vpinsrb xmm8, xmm7, r8d, 0x7f
    vpinsrb xmm7, edi, 0
    vpinsrb xmm4, xmm8, edi, 255
    vpinsrw xmm7, xmm0, word [rcx], 1
    vpinsrw xmm15, sp, 5
    vpinsrw xmm8, xmm1, [r15+r8+0x1000], 5
    vpinsrw xmm1, xmm13, edi, 0
    vpinsrw xmm4, ecx, 0x7f
    vpinsrw xmm0, xmm13, ebp, 0
    vpinsrd xmm1, xmm15, ebp, 0x7f
    vpinsrd xmm4, eax, -1
    vpinsrd xmm15, xmm7, ecx, -1
    vpinsrq xmm8, xmm15, [r8d+later64], 1
    vpinsrq xmm0, rcx, -1
    vpinsrq xmm0, xmm0, rax, 1
    vldmxcsr [edi]
    vstmxcsr [r12+later64]
    vstmxcsr [rdi+rax-128]
    vgatherdps xmm13, [ecx+xmm15*4+5], xmm0
    vpgatherdd xmm1, [xmm1*2+eax], xmm4
    vpgatherdd xmm4, [r12+xmm7*8], xmm13
    vgatherdps ymm9, dword [ymm15*2+rdi+5], ymm15
    vpgatherdd ymm7, [ebx+ymm2*8-128], ymm9
    vgatherdps ymm5, [rsp+ymm12*8], ymm15
    vpgatherqd xmm15, dword [xmm8*2+r15+later64], xmm1
    vpgatherqd xmm15, [xmm0*4+r13d+128], xmm8
    vgatherqps xmm15, [ebx+xmm4*2+later64], xmm4
    vpgatherqd xmm1, dword [rdi+ymm2*8+5], xmm8
    vgatherqps xmm0, dword [eax+ymm5*4+5], xmm7
    vgatherqps xmm15, [ecx+ymm12*2+5], xmm15
    vpgatherdq xmm15, qword [rdi+xmm15*4], xmm0
    vgatherdpd xmm8, qword [r15+xmm1-128], xmm15
    vpgatherdq xmm1, [r8+xmm15*4+5], xmm1
    vgatherdpd ymm2, qword [xmm1*4-128], ymm15
    vgatherdpd ymm7, qword [xmm1*8+rbp], ymm5
    vgatherdpd ymm2, qword [xmm4*4+r15+later64], ymm15
    vgatherqpd xmm0, [xmm4*8+r8], xmm13
    vpgatherqq xmm7, [esp+xmm1*8+0x1000], xmm1
    vgatherqpd xmm4, [esp+xmm0+128], xmm7
    vpgatherqq ymm12, qword [edi+ymm7*8], ymm12
    vgatherqpd ymm5, [ymm0+rsp+128], ymm0
    vpgatherqq ymm7, [ymm7*8+r12], ymm12
    vfnmadd321ps xmm4, xmm8, xmm7
    vfmaddsub231ps xmm1, xmm13, [eax+r8d+later64]
    vfnmadd213ps xmm1, xmm13, xmm8
    vfmsubadd321ps ymm15, ymm15, ymm12
    vfmsubadd123ps ymm7, ymm7, [rax]
    vfmsub312ps ymm12, ymm12, ymm9
    vfnmadd231pd xmm0, xmm0, oword [rsp+128]
    vfnmsub132pd xmm1, xmm8, [rbp+rax*2-128]
    vfmadd123pd xmm15, xmm4, xmm8
    vfmsubadd231pd ymm5, ymm15, ymm12
    vfmsub321pd ymm7, ymm15, ymm5
    vfmaddsub213pd ymm12, ymm15, [rax+128]
    vfmsub231ss xmm4, xmm15, [rsp-128]
    vfmadd231ss xmm4, xmm13, xmm0
    vfnmsub321ss xmm1, xmm0, xmm8
    vfnmsub312sd xmm15, xmm0, xmm1
    vfmsub213sd xmm13, xmm1, xmm13
    vfmadd123sd xmm1, xmm7, qword [rsp+later64]
    vfmaddsubps xmm13, xmm7, xmm4, xmm1
    vfmaddsubpd xmm0, xmm1, xmm0
    vfnmsubpd xmm13, xmm1, oword [r15-128], xmm8
    vfnmaddpd ymm15, ymm5, yword [rax+0x1000], ymm0
    vfmsubpd ymm5, yword [rbp+128], ymm0
    vfnmaddpd ymm9, ymm5, ymm2, ymm9
    vfmsubaddpd xmm15, xmm8, xmm15, xmm4
    vfmsubps xmm13, xmm15, oword [rdi+rbp]
    vfmsubaddps xmm1, xmm13, xmm4, [r12+r12*8]
    vfnmsubps ymm9, ymm2, ymm0, ymm2
    vfmaddsubpd ymm12, ymm15, [rcx+rcx*2+0x1000]
    vfmsubaddps ymm12, ymm2, ymm9, yword [rbp+rax*4+5]
    vfnmaddss xmm15, xmm1, xmm1, xmm8
    vfnmaddss xmm0, xmm13, xmm15
    vfnmaddss xmm8, xmm4, dword [rbp+0x1000], xmm1
    vfnmaddss xmm7, xmm8, xmm15, [rdi+later64]
    vfmsubss xmm1, xmm8, xmm15
    vfmsubss xmm4, xmm0, xmm7, xmm1
    vfnmaddsd xmm15, xmm0, [r12-128], xmm1
    vfmaddsd xmm1, [edi+0x1000], xmm4
    vfmsubsd xmm1, xmm7, [r15], xmm7
    vfnmsubsd xmm8, xmm13, xmm7, xmm13
    vfnmsubsd xmm0, xmm8, [rsp+128]
    vfmsubsd xmm0, xmm7, xmm4, xmm15
    vbcstnebf162ps xmm13, [rcx+rbx*4+later64]
    vbcstnebf162ps xmm0, word [rcx]
    vbcstnebf162ps xmm13, word [rbx+rbp*8]
    vbcstnebf16ps ymm7, word [rbp+5]
    vbcstnebf16ps ymm0, [rel later64]
    vbcstnebf16ps ymm2, [edi+ecx*2+128]
    vbcstnesh2ps xmm4, word [r12]
    vbcstnesh2ps xmm0, [here64]
    vbcstnesh2ps xmm4, [rel later64]
    vbcstnesh2ps ymm2, [here64]
    vbcstnesh2ps ymm0, word [esp+ebp*4+0x1000]
    vbcstnesh2ps ymm15, [rbx+5]
    vcvtneebf162ps xmm7, oword [rdi+r15]
    vcvtneebf162ps xmm13, [here64]
    vcvtneebf162ps xmm15, [esp+128]
    vcvtneebf162ps ymm15, yword [rbp-128]
    vcvtneebf162ps ymm9, [r12]
    vcvtneebf162ps ymm5, [rsp+5]
    vcvtneeph2ps xmm7, [esp+later64]
    vcvtneeph2ps xmm7, [r8+5]
    vcvtneeph2ps xmm1, [r12]
    vcvtneeph2ps ymm12, [r8+0x1000]
    vcvtneeph2ps ymm0, [ecx+later64]
    vcvtneeph2ps ymm0, [rbp+5]
    vcvtneobf162ps xmm0, [ebp+0x1000]
    vcvtneobf162ps xmm15, [r15+later64]
    vcvtneobf162ps xmm8, [rax+128]
    vcvtneobf162ps ymm0, [rdi+rcx*4-128]
    vcvtneobf162ps ymm15, yword [rsp+128]
    vcvtneobf162ps ymm9, [r8+128]
    vcvtneoph2ps xmm15, oword [later64]
    vcvtneoph2ps xmm8, [r15]
    vcvtneoph2ps xmm0, [ebx+128]
    vcvtneoph2ps ymm9, [r12+rbx*2+128]
    vcvtneoph2ps ymm12, [rax+r8*2+0x1000]
    vcvtneoph2ps ymm12, [rax+0x1000]
    vsha512msg1 ymm7, xmm0
    vsha512msg1 ymm0, xmm13
    vsha512msg1 ymm9, xmm4
    vsha512msg2 ymm7, ymm7
    vsha512msg2 ymm9, ymm7
    vsha512msg2 ymm15, ymm7
    vsha512rnds2 ymm9, ymm9, xmm4
    vsha512rnds2 ymm7, ymm7, xmm1
    vsha512rnds2 ymm15, ymm9, xmm1
    vsm3msg1 xmm0, xmm7, xmm0
    vsm3msg1 xmm1, xmm1, xmm8
    vsm3msg1 xmm8, xmm1, xmm0
    vsm3msg2 xmm4, xmm7, xmm13
    vsm3msg2 xmm8, xmm4, xmm1
    vsm3msg2 xmm4, xmm1, xmm7
    vsm3rnds2 xmm15, xmm7, xmm15, -1
    vsm3rnds2 xmm4, xmm1, xmm1, 0x80
    vsm3rnds2 xmm0, xmm0, xmm4, 0
    vsm4key4 xmm15, xmm1, xmm0
    vsm4key4 xmm0, xmm1, [rbx+r15*2]
    vsm4key4 xmm1, xmm4, oword [rbx+128]
    vsm4key4 ymm2, ymm2, ymm15
    vsm4key4 ymm9, ymm7, ymm15
    vsm4key4 ymm9, ymm5, ymm15
    vsm4rnds4 xmm13, xmm4, [r15+0x1000]
    vsm4rnds4 xmm0, xmm1, [r12+rax+0x1000]
    vsm4rnds4 xmm15, xmm1, [r13d+5]
    vsm4rnds4 ymm7, ymm12, ymm2
    vsm4rnds4 ymm7, ymm5, ymm0
    vsm4rnds4 ymm12, ymm12, ymm15
    andn ebx, ebp, [r15+128]
    andn ecx, [rdi+r8*4+128]
    andn ecx, esp, [rel here64+4]
    andn rbp, rbx, qword [rdi+r15*4+5]
    andn rcx, rsp
    andn rcx, r15, qword [r12+rbx*8]
    blsi edi, edi
    blsr esp, edi
    blsr esp, ebp
    blsmsk r8, qword [rbx+rbx]
    blsmsk rbx, r8
    blsi rsp, [r13d-128]
    bzhi ecx, r13d, eax
    bzhi r13d, ebx
    bzhi r13d, [rcx], ebx
    bzhi rax, qword [rbx+r8*2+5], r15
    bzhi r15, rsp
    bzhi r8, rsp, r8
    shlx r8d, [rbp+5], esp
    shlx edi, ecx
    shlx ecx, [rsp+rbx*4+later64], esp
    shlx ebx, ebp, rcx
    shlx ecx, rbx
    shlx ecx, r8d, rcx
    shlx rbx, rbx, rdi
    shlx r12, rdi
    shlx r8, qword [rax+later64], r15
    shlx r12, qword [r8d+0x1000], edi
    shlx rcx, eax
    shlx rcx, r15, edi
    sarx r8d, ecx, ebp
    sarx eax, eax
    sarx edi, r13d, esp
    sarx eax, ebp, r12
    sarx r8d, rdi
    sarx ebp, eax, rsp
    sarx r15, rsp, rbp
    sarx rcx, rcx
    sarx r15, rcx, rax
    sarx r15, qword [r12+rbx*4], eax
    sarx rcx, edi
    sarx rcx, [r8+r8], ebx
    shrx esp, dword [r8+rbx-128], ebx
    shrx edi, edi
    shrx ebp, ebx, esp
    shrx ebp, eax, rax
    shrx ecx, rbp
    shrx esp, edi, rbp
    shrx r12, r15, r12
    shrx rdi, rbx
    shrx rsp, qword [esp+edi*4+128], r15
    shrx rcx, rdi, ebp
    shrx rbp, edi
    shrx rdi, r8, ebx
    mulx ebp, eax, r13d
    pdep esp, ebp
    mulx ecx, r8d, dword [r12+later64]
    mulx rbx, rax, rdi
    mulx rbp, r8
    pdep rsp, rbx, [r8+r15*2+128]
    pext eax, eax, esp
    pext r13d, dword [rdi+later64]
    pext ebp, ecx, dword [rbx+later64]
    pext rcx, rcx, rax
    pext r12, [rel here64+4]
    pext r15, rbx, rcx
    rorx esp, ebx, 1
    rorx r8d, dword [rbp+128], 0x80
    rorx ecx, ecx, 5
    rorx r15, qword [rdi-128], 0x7f
    rorx rax, qword [rel here64+4], 255
    rorx rsp, qword [r15-128], 0x7f
later64:
    nop

bits 32
here32:
    vzeroupper
    vzeroall
    vunpcklps xmm1, xmm1, [ecx+0x1000]
    vunpckhps ymm7, ymm5, ymm7
    vminpd xmm4, xmm4, xmm0
    vsubpd ymm5, ymm5, ymm7
    vaddsubps xmm1, xmm7, oword [esp+0x1000]
    vhsubps ymm0, ymm5, ymm5
    vrsqrtss xmm1, xmm1, xmm4
    vmaxsd xmm1, xmm0, [esp+eax*8-128]
    vpcmpeqb xmm1, xmm7, xmm4
    vpcmpgtb ymm7, ymm2, [esp+ebx*8+5]
    vpmullw xmm0, xmm0, [ebx+0x1000]
    vpaddsb ymm5, ymm7, [edi+128]
    vphsubsw xmm7, xmm0, xmm0
    vphaddw ymm7, ymm7, ymm5
    vaesdeclast xmm4, xmm0, [ebp]
    vaesdeclast ymm5, ymm2, ymm5
    vpsllvq xmm0, xmm1, xmm0
    vpsllvq ymm5, ymm0, ymm2
    vsqrtps xmm0, [ecx]
    vrsqrtps ymm7, ymm7
    vsqrtpd xmm7, xmm1
    vsqrtpd ymm0, [ecx-128]
    vcvttps2dq xmm4, [esp+128]
    vmovsldup ymm5, ymm0
    vpabsd xmm0, xmm1
    vtestps ymm0, ymm0
    vphminposuw xmm1, [here32]
    vucomiss xmm4, dword [edi+edi+128]
    vcomisd xmm7, xmm1
    vcvtps2pd xmm4, xmm0
    vcvtps2pd ymm0, xmm7
    vcvtdq2pd xmm1, xmm1
    vcvtdq2pd ymm2, [esp+4]
    vcvttpd2dq xmm1, xmm0
    vcvtpd2ps xmm1, ymm7
    vcvtpd2dq xmm1, xmm1
    vcvtpd2dq xmm4, [ebx]
    vcvtph2ps xmm1, [here32]
    vcvtph2ps ymm5, xmm0
    vcvtps2ph xmm1, xmm0, 5
    vcvtps2ph oword [later32], ymm5, 0x7f
    vcvtsi2ss xmm1, xmm1, [ebx]
    vcvtss2si ecx, xmm0
    vcvtsi2sd xmm1, xmm4, edi
    vcvtsd2si ebp, xmm7
    vcmpps xmm0, xmm4, [esp+ecx], 0x7f
    vcmpps ymm2, ymm7, [ebx+4], 1
    vcmpunord_qps xmm0, xmm7, xmm0
    vcmpnle_usps ymm0, ymm7, ymm5
    vcmppd xmm7, xmm4, xmm1, 5
    vcmppd ymm7, ymm7, yword [eax+ebp*4], 5
    vcmpngt_uspd xmm1, xmm0, xmm4
    vcmpngt_uqpd ymm7, ymm5, ymm2
    vcmpss xmm0, xmm4, xmm4, 1
    vcmptrue_usss xmm0, xmm4, [ebx+ebp*2]
    vcmpnltss xmm0, xmm1, xmm0
    vcmpsd xmm0, xmm4, qword [ebp+ecx*4-128], 5
    vcmpnge_uqsd xmm1, xmm0, [ebx+ebp*8]
    vshufps xmm7, xmm7, [ebx], 1
    vshufps ymm5, ymm7, yword [ecx-128], -1
    vshufpd xmm7, xmm0, xmm1, 1
    vshufpd ymm0, ymm0, ymm5, 0x80
    vpalignr xmm0, xmm1, [edi+128], 0x7f
    vdpps ymm2, ymm2, [here32], 0x80
    vdppd xmm0, xmm4, [eax+5], 5
    vgf2p8affineinvqb xmm7, xmm4, xmm0, -1
    vgf2p8affineqb ymm5, ymm5, [edi], 255
    vpclmullqlqdq xmm7, xmm1, xmm0
    vpclmulhqlqdq ymm5, ymm0, yword [ebp-128]
    vroundps xmm0, oword [ecx-128], -1
    vroundpd ymm0, ymm7, 0x7f
    vinsertps xmm0, xmm0, [eax], 255
    vroundsd xmm0, xmm0, [ebx+128], 0x7f
    vpcmpistri xmm4, xmm1, 5
    vblendvps xmm4, xmm1, [later32], xmm7
    vblendvps ymm2, ymm7, [esp+128], ymm5
    vpshufd xmm1, xmm1, 0x7f
    vpshufd ymm7, ymm0, 255
    vpshufhw xmm1, [later32], 5
    vpshufhw ymm7, ymm2, 0x7f
    vpshuflw xmm1, xmm0, 5
    vpshuflw ymm0, ymm2, 1
    vpermilpd xmm1, xmm7, xmm0
    vpermilps ymm2, ymm2, ymm5
    vpermilpd xmm7, oword [ebp], 255
    vpermilps ymm2, [ecx], 5
    vpermd ymm2, ymm7, ymm7
    vpermq ymm5, ymm0, 0
    vperm2f128 ymm0, ymm0, ymm5, 255
    vinserti128 ymm5, ymm5, [esp+eax*4+5], 0x80
    vextracti128 [ebx+ecx*2-128], ymm2, 5
    vbroadcasti128 ymm0, oword [ecx+0x1000]
    vbroadcastss xmm1, [ebp-128]
    vbroadcastss ymm2, xmm4
    vpbroadcastq xmm4, [eax+128]
    vbroadcastsd ymm5, xmm7
    vpbroadcastb xmm4, xmm0
    vpbroadcastb ymm7, xmm1
    vpbroadcastb xmm1, [ebx+edi*8+128]
    vpbroadcastb ymm5, byte [0x1234]
    vpbroadcastw xmm0, word [ebx+ecx*4+5]
    vpbroadcastw ymm2, [ebp+4]
    vpmovsxwd xmm4, xmm0
    vpmovzxdq ymm0, [eax+0x1000]
    vpmovsxbd xmm1, [0x1234]
    vpmovzxbd ymm7, qword [edi]
    vpmovsxbq xmm4, word [ebx+128]
    vpmovzxbq ymm5, [ebp+4]
    vpsrlw xmm7, xmm0, xmm0
    vpsraw ymm0, ymm7, xmm4
    vpsrlw xmm4, xmm0, 0x7f
    vpsrlw ymm5, ymm7, 0x80
    vpsrad xmm4, xmm0, 0x80
    vpsrad ymm0, ymm2, 0x80
    vpsllw xmm0, xmm4, 0x7f
    vpsllw ymm5, ymm2, 5
    vpsrldq xmm1, xmm0, 1
    vpslldq ymm7, ymm0, 0
    vmovaps xmm1, oword [ebx+ebx+128]
    vmovaps ymm5, ymm0
    vmovaps [ebx+ebx*8+5], xmm4
    vmovaps yword [ecx+ecx*8+128], ymm7
    vmovdqa xmm7, oword [edi+ecx*4-128]
    vmovupd ymm0, [ebx+ebx*8-128]
    vmovdqa [here32], xmm1
    vmovapd [ebx+ebx*4+128], ymm7
    vmovdqu xmm7, oword [ebp+edi*2+0x1000]
    vmovdqu ymm2, ymm5
    vmovdqu [0x1234], xmm7
    vmovdqu [esp], ymm0
    vmovqqa ymm7, yword [eax+eax*8-128]
    vmovqqa yword [here32], ymm7
    vmovqqu ymm0, ymm2
    vmovqqu yword [esp], ymm2
    vlddqu xmm7, [edi+128]
    vlddqu ymm7, [here32]
    vldqqu ymm2, [eax+ecx*4+0x1000]
    vmovntps [eax+ecx*8-128], xmm1
    vmovntps [eax+0x1000], ymm5
    vmovntpd [0x1234], xmm0
    vmovntpd yword [edi+ecx*8+4], ymm0
    vmovntqq yword [esp+ebx*4+5], ymm0
    vmovntdqa xmm0, [eax+edi-128]
    vmovntdqa ymm7, [edi+eax*4+0x1000]
    vmovddup xmm1, xmm1
    vmovddup ymm0, [ecx+edi*8]
    vmovss xmm0, xmm4, xmm4
    vmovss xmm4, [ebp+eax*8+4]
    vmovss dword [esp+eax*4], xmm0
    vmovsd xmm7, xmm4, xmm7
    vmovsd xmm0, qword [ebp+4]
    vmovsd qword [eax+eax*4+5], xmm0
    vmovlhps xmm1, xmm7, xmm1
    vmovlps xmm7, xmm4, qword [edi+ebp*2+128]
    vmovhps [eax+ebp*8-128], xmm1
    vmovlpd xmm1, xmm7, [ecx]
    vmovlpd [ecx+0x1000], xmm7
    vmovd xmm4, dword [ebx-128]
    vmovd dword [ebx-128], xmm1
    vmovq xmm1, xmm1
    vmovq qword [ebx+ecx*8+5], xmm1
    vmovmskps ebp, xmm7
    vmovmskps ecx, ymm5
    vmovmskpd eax, xmm7
    vmovmskpd eax, ymm5
    vpmovmskb ecx, xmm1
    vpmovmskb edi, ymm7
    vmaskmovdqu xmm4, xmm1
    vmaskmovpd xmm1, xmm4, [ebp+0x1000]
    vmaskmovpd ymm7, ymm2, [ebp-128]
    vmaskmovpd oword [ecx+0x1000], xmm0, xmm0
    vmaskmovpd [ebp+5], ymm7, ymm2
    vpmaskmovd xmm7, xmm7, oword [eax+eax+5]
    vpmaskmovd ymm2, ymm7, yword [eax+128]
    vpmaskmovq xmm1, xmm0, [ecx+4]
    vpmaskmovq ymm7, ymm5, [ebp]
    vpmaskmovq [ebx], xmm4, xmm7
    vpmaskmovq yword [edi+ecx], ymm2, ymm5
    vpextrb eax, xmm4, -1
    vpextrw ebp, xmm0, 0
    vpextrw [edi+4], xmm0, 0
    vpextrd ebp, xmm0, -1
    vpinsrb xmm0, xmm0, ebx, -1
    vpinsrw xmm4, xmm4, word [ebx+ebp+4], 5
    vpinsrw xmm1, xmm0, edi, 0x7f
    vpinsrd xmm7, xmm4, dword [esp+ecx*4+5], 1
    vldmxcsr [eax-128]
    vgatherdps xmm4, [xmm7*2+ecx+4], xmm1
    vgatherdps ymm5, dword [ymm7*4+ecx+5], ymm5
    vgatherqps xmm0, [xmm7+128], xmm0
    vpgatherqd xmm0, [ymm2], xmm4
    vpgatherdq xmm7, [xmm7*2+ecx+5], xmm4
    vgatherdpd ymm5, [eax+xmm0*8+5], ymm2
    vpgatherqq xmm0, qword [xmm4+ecx], xmm4
    vpgatherqq ymm5, qword [ymm7*2+edi-128], ymm7
    vfmsubadd132ps xmm7, xmm1, oword [here32]
    vfnmsub312ps ymm5, ymm7, ymm5
    vfnmadd132pd xmm0, xmm4, [esp]
    vfmadd213pd ymm5, ymm5, [ebx]
    vfmadd213ss xmm4, xmm4, xmm7
    vfnmsub213sd xmm0, xmm1, [ebp+ecx*4+128]
    vfnmaddps xmm4, xmm1, xmm1, xmm1
    vfmsubpd ymm2, ymm0, ymm0, ymm0
    vfnmaddpd xmm0, xmm0, xmm4, xmm4
    vfmaddpd ymm0, ymm7, ymm7, yword [0x1234]
    vfmsubss xmm0, xmm4, xmm7, xmm1
    vfnmaddss xmm7, xmm7, xmm1, [edi+ebp*4+5]
    vfmsubsd xmm4, xmm1, [eax+0x1000], xmm4
    vfnmsubsd xmm1, xmm1, xmm4, xmm1
    vbcstnebf16ps xmm0, word [eax+ebp*8]
    vbcstnebf162ps ymm7, [esp-128]
    vbcstnesh2ps xmm7, [later32]
    vbcstnesh2ps ymm5, word [edi+ebx+5]
    vcvtneebf162ps xmm1, [0x1234]
    vcvtneebf162ps ymm7, yword [ebx+0x1000]
    vcvtneeph2ps xmm7, [eax]
    vcvtneeph2ps ymm0, [ecx+ebx*4-128]
    vcvtneobf162ps xmm7, [esp+ebp*4+0x1000]
    vcvtneobf162ps ymm0, [esp+0x1000]
    vcvtneoph2ps xmm0, [edi+ebx*2+128]
    vcvtneoph2ps ymm7, yword [esp+0x1000]
    vsha512msg1 ymm0, xmm4
    vsha512msg2 ymm0, ymm2
    vsha512rnds2 ymm2, ymm7, xmm1
    vsm3msg1 xmm0, xmm0, xmm7
    vsm3msg2 xmm1, xmm4, xmm4
    vsm3rnds2 xmm7, xmm7, xmm7, 255
    vsm4key4 xmm1, xmm0, oword [eax+ecx*2]
    vsm4key4 ymm5, ymm0, [esp+ecx*2+0x1000]
    vsm4rnds4 xmm7, xmm1, [edi+4]
    vsm4rnds4 ymm7, ymm2, [esp+eax*8]
    andn ebx, ebp, dword [edi-128]
    blsr edi, [esp+5]
    bzhi ebx, eax, esp
    shlx ebx, dword [0x1234], ecx
    sarx ebx, esp, eax
    shrx ebp, ebp, eax
    mulx ecx, ebp, esp
    pext ecx, ecx, eax
    rorx ecx, eax, 0
later32:
    nop

bits 16
here16:
    vzeroupper
    vaesdeclast xmm7, xmm4, xmm0
    vpsllvq xmm7, xmm4, xmm7
    vsqrtpd xmm0, xmm1
    vmovshdup xmm1, [eax+0x1000]
    vcvttps2dq ymm0, ymm0
    vpabsb xmm4, [bx+di+4]
    vpabsb ymm2, ymm5
    vucomiss xmm4, [bx]
    vcvtps2pd ymm2, oword [0x1234]
    vcvtdq2pd xmm0, xmm7
    vcvtpd2dq xmm0, [si]
    vcvtph2ps ymm5, [ecx+0x1000]
    vcvtps2ph [ebx-128], xmm1, 0x80
    vcvttsd2si ecx, xmm1
    vcmpps xmm7, xmm7, xmm0, 0
    vcmpps ymm2, ymm7, [ebp+eax*2+4], 0x80
    vcmpnlt_uqps xmm4, xmm7, xmm7
    vcmple_oqss xmm4, xmm7, [bp+si]
    vcmpsd xmm4, xmm1, xmm1, 255
    vpblendw ymm7, ymm0, [later16], 0x80
    vdppd xmm7, xmm7, xmm4, 0x7f
    vpclmullqlqdq ymm0, ymm5, ymm2
    vpcmpestrm xmm4, xmm7, 255
    vpshufhw xmm7, oword [0x1234+4], 1
    vpshufhw ymm2, ymm5, 5
    vpermilps xmm4, xmm1, [si-128]
    vpermilpd ymm2, ymm0, ymm2
    vperm2i128 ymm5, ymm5, ymm2, -1
    vextractf128 xmm7, ymm2, 255
    vpbroadcastb ymm0, byte [0x1234]
    vpmovsxbq ymm0, dword [0x1234]
    vpsrlq xmm1, xmm0, [edi]
    vmovups [bp+si], xmm1
    vmovdqu xmm1, [bx]
    vlddqu ymm7, [eax+eax*2+4]
    vldqqu ymm2, [0x1234-128]
    vmovntdq yword [0x1234-128], ymm2
    vmovntqq yword [esp], ymm2
    vmovddup xmm7, [bx+di]
    vmovsd xmm4, xmm7, xmm0
    vmovlps xmm1, xmm7, [bp+si]
    vmovlpd [bp+si+0x1000], xmm7
    vmovmskps ebx, ymm7
    vmovmskpd ebp, xmm1
    vmovmskpd ebp, ymm0
    vpmaskmovd [0x1234-128], ymm0, ymm2
    vpmaskmovd ymm2, ymm5, [bx]
    vpextrw ecx, xmm4, 255
    vpextrd esp, xmm7, 5
    vpinsrd xmm1, xmm7, eax, 0x80
    vgatherdps ymm5, [ebp+ymm0*4+5], ymm2
    vgatherqpd ymm7, [ymm5*2+eax-128], ymm7
    vfmsub213ps ymm5, ymm2, ymm5
    vfnmadd213pd xmm4, xmm4, oword [0x1234+5]
    vfmaddsub231pd ymm5, ymm7, yword [0x1234+4]
    vfmsub123sd xmm4, xmm0, xmm1
    vfmsubaddps xmm1, xmm4, xmm7, xmm4
    vfmsubps ymm0, ymm2, [bx], ymm7
    vfnmsubps xmm0, xmm4, xmm4, xmm1
    vfmaddsd xmm0, xmm0, xmm4, [ecx+5]
    vbcstnebf162ps ymm2, [0x1234-128]
    vcvtneobf162ps xmm0, oword [eax-128]
    vsm3msg1 xmm7, xmm7, xmm1
    vsm4key4 ymm2, ymm0, [si+5]
    andn eax, eax, ebx
    bextr eax, ecx, ebx
    sarx edi, eax, ebp
    shrx esp, dword [ebx-128], esp
later16:
    nop

; Instructions with no operands, which would be labels, and no bytes, if their names weren't known
bits 64
    endbr32
    endbr64
    enclv
    vmcall
    vmlaunch
    vmresume
    vmxoff
    pconfig
    wrmsrns
    pbndkb
    monitor
    mwait
    clac
    stac
    encls
    vmfunc
    xend
    xtest
    enclu
    vmrun
    vmmcall
    vmload
    vmsave
    stgi
    clgi
    invlpga
    serialize
    monitorx
    mwaitx
    clzero
    vmgexit
    xsusldtrk
    xresldtrk
    pvalidate
    setssbsy
    saveprevssp
    rmpadjust
    monitord
    wbnoinvd
    pcommit
    ud2a
    femms
    getsec
    rsm
    ud1
    ud2b
    ud0
    int1
    int01
    icebp
    leavew
    retw
    retnw
    retfw
    retfd
    xstore
    xcryptecb
    xcryptcbc
    xcryptctr
    xcryptcfb
    xcryptofb
    montmul
    xsha1
    xsha256
    xgetbv
    eretu
    uiret
    testui
    clui
    stui
    rdmsrlist
    erets
    skinit
    rdpkru
    monitorq
    udb
    leaveq
    retq
    retnq
    retfq
bits 32
    retnd
    retd
    leaved
    salc
    endbr32
    endbr64
    enclv
    vmcall
    vmlaunch
    vmresume
    vmxoff
    pconfig
    wrmsrns
    pbndkb
    monitor
    mwait
    clac
    stac
    encls
    vmfunc
    xend
    xtest
    enclu
    vmrun
    vmmcall
    vmload
    vmsave
    stgi
    clgi
    invlpga
    serialize
    monitorx
    mwaitx
    clzero
    vmgexit
    xsusldtrk
    xresldtrk
    pvalidate
    setssbsy
    saveprevssp
    rmpadjust
    monitord
    wbnoinvd
    pcommit
    ud2a
    femms
    getsec
    rsm
    ud1
    ud2b
    ud0
    int1
    int01
    icebp
    leavew
    retw
    retnw
    retfw
    retfd
    xstore
    xcryptecb
    xcryptcbc
    xcryptctr
    xcryptcfb
    xcryptofb
    montmul
    xsha1
    xsha256
    xgetbv
    monitorw
bits 16
    retnd
    retd
    leaved
    salc
    endbr32
    endbr64
    enclv
    vmcall
    vmlaunch
    vmresume
    vmxoff
    pconfig
    wrmsrns
    pbndkb
    monitor
    mwait
    clac
    stac
    encls
    vmfunc
    xend
    xtest
    enclu
    vmrun
    vmmcall
    vmload
    vmsave
    stgi
    clgi
    invlpga
    serialize
    monitorx
    mwaitx
    clzero
    vmgexit
    xsusldtrk
    xresldtrk
    pvalidate
    setssbsy
    saveprevssp
    rmpadjust
    monitord
    wbnoinvd
    pcommit
    ud2a
    femms
    getsec
    rsm
    ud1
    ud2b
    ud0
    int1
    int01
    icebp
    leavew
    retw
    retnw
    retfw
    retfd
    xstore
    xcryptecb
    xcryptcbc
    xcryptctr
    xcryptcfb
    xcryptofb
    montmul
    xsha1
    xsha256
    xgetbv
    monitorw
