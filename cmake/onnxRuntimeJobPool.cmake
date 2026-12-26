#[[ Included at the end of ONNX Runtime's project() call. Its attention kernels (flash attention and
    XQA) can take over 5 GB each to compile, more than the 4 GB a parallel job is sized for, so only
    two of them run at once while the rest of the build keeps every job. Both targets exist only
    for CUDA architectures from 80. ]]
set_property(GLOBAL PROPERTY JOB_POOLS heavyKernels=2)

function(limit_heavy_kernels)
  foreach(TARGET_NAME onnxruntime_providers_cuda_flash_attention onnxruntime_providers_cuda_xqa)
    if(TARGET ${TARGET_NAME})
      set_property(TARGET ${TARGET_NAME} PROPERTY JOB_POOL_COMPILE heavyKernels)
    endif()
  endforeach()
endfunction()

cmake_language(DEFER CALL limit_heavy_kernels)
