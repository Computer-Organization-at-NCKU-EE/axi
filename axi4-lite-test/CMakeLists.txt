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
set(AXI_INC_DIR ${CMAKE_SOURCE_DIR}/../include)
set(HDL_SRCS
    ${AXI_SRC_DIR}/axi_pkg.sv
    ${AXI_SRC_DIR}/axi_intf.sv
    ${AXI_SRC_DIR}/axi_lite_xbar.sv)

add_executable(verilator_sim sim_main.cpp)

verilate(verilator_sim
         PREFIX VTestbench
         INCLUDE_DIRS ${AXI_INC_DIR}
         TOP_MODULE Testbench
         VERILATOR_ARGS -Wno-fatal
         TRACE_FST
         SOURCES ${HDL_SRCS} Testbench.sv Manager.sv Subordinate.sv
)
