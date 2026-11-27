const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sharpyuv_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    sharpyuv_mod.addIncludePath(b.path("."));
    sharpyuv_mod.addIncludePath(b.path("src"));
    sharpyuv_mod.addCSourceFiles(.{ .language = .c, .root = b.path("sharpyuv"), .files = &.{
        "sharpyuv_avx2.c",
        "sharpyuv.c",
        "sharpyuv_cpu.c",
        "sharpyuv_csp.c",
        "sharpyuv_dsp.c",
        "sharpyuv_gamma.c",
        "sharpyuv_neon.c",
        "sharpyuv_sse2.c",
    } });
    const sharpyuv_lib = b.addLibrary(.{
        .name = "sharpyuv",
        .root_module = sharpyuv_mod,
    });

    const cpu = target.result.cpu;
    const has_neon =
        if (cpu.arch.isArm())
            std.Target.arm.featureSetHas(cpu.features, .neon)
        else if (cpu.arch.isAarch64())
            std.Target.aarch64.featureSetHas(cpu.features, .neon)
        else
            false;
    const has_sse2 =
        if (cpu.arch.isX86())
            std.Target.x86.featureSetHas(cpu.features, .sse2)
        else
            false;
    const has_sse4_1 =
        if (cpu.arch.isX86())
            std.Target.x86.featureSetHas(cpu.features, .sse4_1)
        else
            false;
    const has_avx2 =
        if (cpu.arch.isX86())
            std.Target.x86.featureSetHas(cpu.features, .avx2)
        else
            false;
    const webp_config = b.addConfigHeader(.{
        .style = .blank,
        .include_path = "config.h",
    }, .{
        .WEBP_HAVE_SSE2 = has_sse2,
        .WEBP_HAVE_SSE41 = has_sse4_1,
        .WEBP_HAVE_AVX2 = has_avx2,
        .WEBP_HAVE_NEON = has_neon,
        .WEBP_NEAR_LOSSLESS = true, // enable near lossless encoding
        .WEBP_USE_THREAD = true, // enable thread support
    });

    const webp_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        // .link_libc = true,
    });
    webp_mod.addIncludePath(b.path("."));
    webp_mod.linkLibrary(sharpyuv_lib);
    webp_mod.addConfigHeader(webp_config);
    webp_mod.addCSourceFiles(.{ .language = .c, .root = b.path("src"), .files = &.{
        "dec/alpha_dec.c",
        "dec/buffer_dec.c",
        "dec/frame_dec.c",
        "dec/idec_dec.c",
        "dec/io_dec.c",
        "dec/quant_dec.c",
        "dec/tree_dec.c",
        "dec/vp8_dec.c",
        "dec/vp8l_dec.c",
        "dec/webp_dec.c",
        "dsp/alpha_processing.c",
        "dsp/alpha_processing_mips_dsp_r2.c",
        "dsp/alpha_processing_neon.c",
        "dsp/alpha_processing_sse2.c",
        "dsp/alpha_processing_sse41.c",
        "dsp/cost.c",
        "dsp/cost_mips32.c",
        "dsp/cost_mips_dsp_r2.c",
        "dsp/cost_neon.c",
        "dsp/cost_sse2.c",
        "dsp/cpu.c",
        "dsp/dec.c",
        "dsp/dec_clip_tables.c",
        "dsp/dec_mips32.c",
        "dsp/dec_mips_dsp_r2.c",
        "dsp/dec_msa.c",
        "dsp/dec_neon.c",
        "dsp/dec_sse2.c",
        "dsp/dec_sse41.c",
        "dsp/enc.c",
        "dsp/enc_mips32.c",
        "dsp/enc_mips_dsp_r2.c",
        "dsp/enc_msa.c",
        "dsp/enc_neon.c",
        "dsp/enc_sse2.c",
        "dsp/enc_sse41.c",
        "dsp/filters.c",
        "dsp/filters_mips_dsp_r2.c",
        "dsp/filters_msa.c",
        "dsp/filters_neon.c",
        "dsp/filters_sse2.c",
        "dsp/lossless_avx2.c",
        "dsp/lossless.c",
        "dsp/lossless_enc_avx2.c",
        "dsp/lossless_enc.c",
        "dsp/lossless_enc_mips32.c",
        "dsp/lossless_enc_mips_dsp_r2.c",
        "dsp/lossless_enc_msa.c",
        "dsp/lossless_enc_neon.c",
        "dsp/lossless_enc_sse2.c",
        "dsp/lossless_enc_sse41.c",
        "dsp/lossless_mips_dsp_r2.c",
        "dsp/lossless_msa.c",
        "dsp/lossless_neon.c",
        "dsp/lossless_sse2.c",
        "dsp/lossless_sse41.c",
        "dsp/rescaler.c",
        "dsp/rescaler_mips32.c",
        "dsp/rescaler_mips_dsp_r2.c",
        "dsp/rescaler_msa.c",
        "dsp/rescaler_neon.c",
        "dsp/rescaler_sse2.c",
        "dsp/ssim.c",
        "dsp/ssim_sse2.c",
        "dsp/upsampling.c",
        "dsp/upsampling_mips_dsp_r2.c",
        "dsp/upsampling_msa.c",
        "dsp/upsampling_neon.c",
        "dsp/upsampling_sse2.c",
        "dsp/upsampling_sse41.c",
        "dsp/yuv.c",
        "dsp/yuv_mips32.c",
        "dsp/yuv_mips_dsp_r2.c",
        "dsp/yuv_neon.c",
        "dsp/yuv_sse2.c",
        "dsp/yuv_sse41.c",
        "enc/alpha_enc.c",
        "enc/analysis_enc.c",
        "enc/backward_references_cost_enc.c",
        "enc/backward_references_enc.c",
        "enc/config_enc.c",
        "enc/cost_enc.c",
        "enc/filter_enc.c",
        "enc/frame_enc.c",
        "enc/histogram_enc.c",
        "enc/iterator_enc.c",
        "enc/near_lossless_enc.c",
        "enc/picture_csp_enc.c",
        "enc/picture_enc.c",
        "enc/picture_psnr_enc.c",
        "enc/picture_rescale_enc.c",
        "enc/picture_tools_enc.c",
        "enc/predictor_enc.c",
        "enc/quant_enc.c",
        "enc/syntax_enc.c",
        "enc/token_enc.c",
        "enc/tree_enc.c",
        "enc/vp8l_enc.c",
        "enc/webp_enc.c",
        "utils/bit_reader_utils.c",
        "utils/bit_writer_utils.c",
        "utils/color_cache_utils.c",
        "utils/filters_utils.c",
        "utils/huffman_encode_utils.c",
        "utils/huffman_utils.c",
        "utils/palette.c",
        "utils/quant_levels_dec_utils.c",
        "utils/quant_levels_utils.c",
        "utils/random_utils.c",
        "utils/rescaler_utils.c",
        "utils/thread_utils.c",
        "utils/utils.c",
    } });
    const webp_lib = b.addLibrary(.{
        .name = "webp",
        .root_module = webp_mod,
    });
    webp_lib.installHeadersDirectory(b.path("src/webp"), "webp", .{});
    b.installArtifact(webp_lib);

    // TODO: expose module by translating:
    // webp/decode.h
    // webp/demux.h
    // webp/encode.h
    // webp/format_constants.h
    // webp/mux.h
    // webp/mux_types.h
    // webp/types.h
}
