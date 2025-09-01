# CMake version requirements
cmake_minimum_required(VERSION 3.21...3.28)
if(${CMAKE_VERSION} VERSION_LESS 3.28)
    cmake_policy(VERSION ${CMAKE_MAJOR_VERSION} ${CMAKE_MINOR_VERSION})
endif()

# project information
project(PULP-AXI VERSION 0.1.0
        DESCRIPTION "PULP-Platform AXI Test"
        LANGUAGES CXX)

# set C standard
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED True)

# find verilator
find_package(verilator HINTS ${VERILATOR_ROOT})
set(AXI_SRC_DIR ${CMAKE_SOURCE_DIR}/../src)
set(AXI_TEST_DIR ${CMAKE_SOURCE_DIR}/../test)
set(AXI_INC_DIR ${CMAKE_SOURCE_DIR}/../include)
set(HDL_SRCS
    ${AXI_SRC_DIR}/cf_math_pkg.sv
    ${AXI_SRC_DIR}/spill_register.sv
    ${AXI_SRC_DIR}/fifo.sv
    ${AXI_SRC_DIR}/counter.sv
    ${AXI_SRC_DIR}/addr_decode.sv
    ${AXI_SRC_DIR}/axi_pkg.sv
    ${AXI_SRC_DIR}/axi_intf.sv
    ${AXI_SRC_DIR}/axi_cut.sv
    ${AXI_SRC_DIR}/axi_lite_mux.sv
    ${AXI_SRC_DIR}/axi_lite_demux.sv
    ${AXI_SRC_DIR}/axi_lite_to_axi.sv
    ${AXI_SRC_DIR}/axi_lite_regs.sv
    ${AXI_SRC_DIR}/axi_err_slv.sv
    ${AXI_SRC_DIR}/axi_lite_xbar.sv
)

add_executable(verilator_sim sim_main.cpp)

verilate(verilator_sim
         PREFIX VTestbench
         INCLUDE_DIRS ${AXI_INC_DIR}
         TOP_MODULE Testbench
         VERILATOR_ARGS -sv -Wno-fatal --timing
         TRACE_FST
         SOURCES ${HDL_SRCS} Testbench.sv Halt.sv TextBuffer.sv FakeCore.sv
)
