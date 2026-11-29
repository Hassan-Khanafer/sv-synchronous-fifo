import subprocess
from pathlib import Path

''' 
Last update: 11/29/26
Engineer: Hassan Khanafer

Purpose of File: 3 sections

Section 1: Runs all of our directed test cases we developped inside the 'tb/tests' path. It then iterates through the results logs in 'regression_results/individual_clogs'
to determine which tests have failed, which have passed, and so on. The former information is then put inside the high level summary.

Section 2: Iterate through log files and determine which have 'passed', which have 'failed' and summarize the whole inside the 'high_level_summary' file.

Section 3: Merge Coverage.dat files into 'merged.dat' and write them to 'high_level_summary'. Write results of section 2 to 'high_level_summary' file. Print summary.
'''

###########################CONSTANTS######################################
TESTS_FOLDER_PATH = Path('/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/tb/uvm/tests')
RESULTS_FOLDER_PATH = Path('/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs')
HIGH_LEVEL_SUMMARY_PATH = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/high_level_summary'
CURRENT_WORKING_DIRECTORY = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo'
COVERAGE_MERGE_COMMAND = "verilator_coverage --write regression_results/individual_coverage_files/merged.dat regression_results/individual_coverage_files/*"
COVERAGE_SUMMARY_COMMAND = "verilator_coverage --report summary regression_results/merged.dat"

###########################SECTION 1######################################
for file in TESTS_FOLDER_PATH.iterdir():
    if file.name == "fifo_base_test.sv" or file.name == "fifo_directed_tests.svh" or file.name == ".DS_Store" or file.name == "fifo_directed_base_test.sv":
        continue
    else:
       current_file = file.stem
       result = subprocess.run(
       ["./obj_dir/fifo_uvm/Vfifo_tb", "+UVM_TESTNAME=" + current_file, '+verilator+coverage+file+regression_results/individual_coverage_files/'+current_file, '.dat'],       # Pass arguments as a list to prevent shell injection
       capture_output=True,# Captures both stdout and stderr
       text=True,          # Decodes output from bytes to a string
       check=False,
       cwd = CURRENT_WORKING_DIRECTORY)

       path_to_folder = "/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs/"+ current_file + '.txt'
       
       with open(path_to_folder, 'w') as file:
          file.write("Output:" + result.stdout)
          file.write('Error:' + result.stderr)

###############################SECTION 2#################################
PASSES = 0
FAILS = 0
list_of_failed_tests = []
TARGET1 = "UVM_ERROR :    0"
TARGET2 = "UVM_FATAL :    0"
for file in RESULTS_FOLDER_PATH.iterdir():
    no_errors = False
    no_fatals = False
    this_test_passed = False
    with open(file, "r", encoding="utf-8") as file:
        for line in file:
            if TARGET1 in line:
                no_errors = True
            if TARGET2 in line:
                no_fatals = True
            if (no_errors and no_fatals):
                PASSES += 1
                this_test_passed = True
                no_errors = False
                no_fatals = False
    if (not this_test_passed):
        FAILS += 1
        list_of_failed_tests.append(file.name)
    else:
        continue


###########################SECTION 3####################################
#Merge the coverage
coverage_folder = Path(CURRENT_WORKING_DIRECTORY) / "regression_results/individual_coverage_files/"

# Find all individual coverage files
coverage_files = [
    str(file)
    for file in coverage_folder.glob("*")
    if file.name != "merged.dat"
]

# Merge coverage
subprocess.run(
    [
        "verilator_coverage",
        "--write",
        str(coverage_folder / "merged.dat"),
        *coverage_files
    ],
    cwd=CURRENT_WORKING_DIRECTORY,
    check=True
)

#Summarize the coverage
summary_result = subprocess.run(
['verilator_coverage','--report','summary','regression_results/individual_coverage_files/merged.dat'],       # Pass arguments as a list to prevent shell injection
capture_output=True,# Captures both stdout and stderr
text=True,          # Decodes output from bytes to a string
check=False,
cwd = CURRENT_WORKING_DIRECTORY)

#Create, Write, and print 'high_level_summary'
with open(HIGH_LEVEL_SUMMARY_PATH, 'w') as file:
    file.write(f"""====================================TEST RESULTS====================================
               NUMBER OF TESTS PASSED = {PASSES}
               NUMBER OF TESTS FAILED = {FAILS}
               TESTS FAILED ARE: {list_of_failed_tests}
               
               {summary_result.stdout}
               {summary_result.stderr}
=====================================================================================
               """)
    
with open(HIGH_LEVEL_SUMMARY_PATH, "r", encoding="utf-8") as file:
    print(file.read())