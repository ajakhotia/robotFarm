#[[ Included at the end of ONNX Runtime's project() call. Its language model kernels take 3 to over
    5 GB each to compile, where a parallel job is sized for 4 GB, so only three of them run at once
    while the rest of the build keeps every job. Which of these targets exist depends on the CUDA
    architectures. ]]
set_property(GLOBAL PROPERTY JOB_POOLS heavyKernels=3)

function(limit_heavy_kernels)
  foreach(KERNELS flash_attention xqa llm sm90_tma sm120_tma)
    if(TARGET onnxruntime_providers_cuda_${KERNELS})
      set_property(TARGET onnxruntime_providers_cuda_${KERNELS} PROPERTY JOB_POOL_COMPILE heavyKernels)
    endif()
  endforeach()
endfunction()

cmake_language(DEFER CALL limit_heavy_kernels)
