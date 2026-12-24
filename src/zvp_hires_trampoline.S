/* ZV-E10 libmpr.so :: XavcMovieWriterFilter::SetParam (0x006376D8) Thumb-2 复原跳板
 *
 * 前 8 字节原厂序言 (libmpr.so 0x006376D8..0x006376DF):
 *   f8 b5     push {r3, r4, r5, r6, r7, lr}
 *   04 46     mov  r4, r0
 *   00 af     add  r7, sp, #0
 *   9a 48     ldr  r0, [pc, #616]   @ 取 *(libmpr_base + 0x00637948) = " SetWriteAttribute "
 * 后续 0x006376E0 为 mov r6, r1，故恢复跳转目标为 (libmpr_base + 0x006376E0) | 1。
 */
.syntax unified
.thumb
.section .text

.balign 4
.global zvp_hires_orig_set_param
.hidden zvp_hires_orig_set_param
.thumb_func
zvp_hires_orig_set_param:
    push    {r3, r4, r5, r6, r7, lr}
    mov     r4, r0
    add     r7, sp, #0
    ldr     r0, zvp_hires_setparam_log_slot
    ldr.w   pc, [pc, #0]
.balign 4
.global zvp_hires_setparam_resume_slot
.hidden zvp_hires_setparam_resume_slot
zvp_hires_setparam_resume_slot:
    .word   0
.global zvp_hires_setparam_log_slot
.hidden zvp_hires_setparam_log_slot
zvp_hires_setparam_log_slot:
    .word   0

/* Trampolin tkhd libmpr.so+0x85D39C: 8 byte asli lalu lanjut di +8 */
.syntax unified
.text
.thumb
.balign 4
.global zvp_hires_orig_tkhd
.hidden zvp_hires_orig_tkhd
.type zvp_hires_orig_tkhd, %function
.thumb_func
zvp_hires_orig_tkhd:
    push.w  {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, #0xdc
    add     r7, sp, #0x10
    ldr.w   pc, [pc, #0]            @ instruksi ini rata 4 byte, literal tepat di +4
.balign 4
.global zvp_hires_tkhd_resume_slot
.hidden zvp_hires_tkhd_resume_slot
zvp_hires_tkhd_resume_slot:
    .word   0
.size zvp_hires_orig_tkhd, . - zvp_hires_orig_tkhd

.section .note.GNU-stack,"",%progbits
