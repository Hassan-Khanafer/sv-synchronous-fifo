import subprocess
import random
from pathlib import Path

''' 
Last update: 12/03/26
Engineer: Hassan Khanafer

Purpose of File: 3 sections that run either the list of random tests or directed tests. Depends on the user input

Section 1: Runs all of our directed test cases we developped inside the 'tb/directed_tests' path. It then iterates through the results logs in 'regression_results/individual_clogs'
to determine which tests have failed, which have passed, and so on. The former information is then put inside the high level summary.

Section 2: Iterate through log files and determine which have 'passed', which have 'failed' and summarize the whole inside the 'high_level_summary_direct' file.

Section 3: Merge Coverage.dat files into 'merged.dat' and write them to 'high_level_summary_direct'. Write results of section 2 to 'high_level_summary_direct' file. Print summary.
'''
###########################CONSTANTS######################################

#CONSTANTS FOR DIRECTED TESTS
TESTS_FOLDER_PATH = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/tb/uvm/directed_tests'
COMMAND_TO_COVERAGE_DIRECT = '+verilator+coverage+file+regression_results/individual_coverage_files_direct/'
PATH_TO_INDIVIDUAL_LOGS_DIRECT = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs_direct/'
RESULTS_FOLDER_PATH_DIRECT = Path('/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs_direct')
PATH_TO_INDIVIDUAL_COVERAGE_DIRECT = 'regression_results/individual_coverage_files_direct/'
MERGED_COVERAGE_LOCATION_DIRECT = 'regression_results/individual_coverage_files_direct/merged.dat'
HIGH_LEVEL_SUMMARY_PATH_DIRECT = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/high_level_summary_direct.txt'
SEED_DIRECT = ''

#CONSTANTS FOR RANDOM TESTS
RANDOM_TEST_FOLDER_PATH = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/tb/uvm/random_tests'
COMMAND_TO_COVERAGE_RANDOM = '+verilator+coverage+file+regression_results/individual_coverage_files_random/'
PATH_TO_INDIVIDUAL_LOGS_RANDOM = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs_random/'
RESULTS_FOLDER_PATH_RANDOM = Path('/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/individual_logs_random')
PATH_TO_INDIVIDUAL_COVERAGE_RANDOM = 'regression_results/individual_coverage_files_random/'
MERGED_COVERAGE_LOCATION_RANDOM = 'regression_results/individual_coverage_files_random/merged.dat'
HIGH_LEVEL_SUMMARY_PATH_RANDOM = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo/regression_results/high_level_summary_random.txt'

#CONSTANTS IN COMMON
CURRENT_WORKING_DIRECTORY = '/Users/hassankhanafer/ASIC-Projects/sv-synchronous-fifo'





def discrete_or_random_test (type: str):
    #LOCAL VARIABLES 
    list_of_seeds = [] #For printing purposes
    list_of_tests = []
    #The following conditional statements prior to section 1 determine whether we are going to use the constants made specifically for the directed tests or for the random tests
    if (type == 'direct'):
        actual_path = Path(TESTS_FOLDER_PATH)
        coverage_command = COMMAND_TO_COVERAGE_DIRECT
        log_path = PATH_TO_INDIVIDUAL_LOGS_DIRECT
        actual_results_folder_path = RESULTS_FOLDER_PATH_DIRECT
        actual_individual_coverage_path = PATH_TO_INDIVIDUAL_COVERAGE_DIRECT
        actual_merged_coverage_location = MERGED_COVERAGE_LOCATION_DIRECT
        actual_high_level_summary = HIGH_LEVEL_SUMMARY_PATH_DIRECT
        actual_seed = SEED_DIRECT
    elif (type == 'random'):
        #Prompting user to determine if he wants to manually put in a seed of wants the code to automaticallt generate one
        while True:
            try:
                manual_or_automatic_seed = input("Do you want to manually choose a seed or generate one automatically? Valid answers are 'MANUAL' or 'AUTO': ")
                if manual_or_automatic_seed == "MANUAL" or manual_or_automatic_seed == "AUTO":
                    break  # Input is valid, exit the loop
                else:
                    print("Not a vild input, choose from the valid options we gave you")
            except ValueError:
                print("Invalid input. Please enter a whole number.")

        #If its manual, we direclty set the seed here to be used later. If the user wants random seeds generated for each test, we have to handle that in the for loop running thorugh all tests         
        if manual_or_automatic_seed == 'MANUAL':
            SEED_NUMBER = int(input('Enter a positive seed number: '))
            actual_seed = '+verilator+seed+' + str(SEED_NUMBER)

        actual_path = Path(RANDOM_TEST_FOLDER_PATH)
        coverage_command = COMMAND_TO_COVERAGE_RANDOM
        log_path = PATH_TO_INDIVIDUAL_LOGS_RANDOM
        actual_results_folder_path = RESULTS_FOLDER_PATH_RANDOM
        actual_individual_coverage_path = PATH_TO_INDIVIDUAL_COVERAGE_RANDOM
        actual_merged_coverage_location = MERGED_COVERAGE_LOCATION_RANDOM
        actual_high_level_summary = HIGH_LEVEL_SUMMARY_PATH_RANDOM
         

###########################SECTION 1######################################
    for file in actual_path.iterdir():
        if file.name == "fifo_base_test.sv" or file.name == "fifo_directed_tests.svh" or file.name == ".DS_Store" or file.name == "fifo_directed_base_test.sv":
            continue
        else:
            list_of_tests.append(file.name)
            if (type == 'random'):
                #We handle random seed generation for each individual tests
                if (manual_or_automatic_seed == 'AUTO'):
                    SEED_NUMBER = random.randint(1, 10000)
                    SEED_RANDOM = '+verilator+seed+' + str(SEED_NUMBER)
                    actual_seed = SEED_RANDOM
                list_of_seeds.append(str(SEED_NUMBER))        
            #We run the tests by iterating through the test files and running the appropriate verilator command to run them
            current_file = file.stem
            result = subprocess.run( #Run the different tests files
            ["./obj_dir/fifo_uvm/Vfifo_tb", "+UVM_TESTNAME=" + current_file, coverage_command + current_file + '.dat', actual_seed],       # Pass arguments as a list to prevent shell injection
            capture_output=True,# Captures both stdout and stderr
            text=True,          # Decodes output from bytes to a string
            check=False,
            cwd = CURRENT_WORKING_DIRECTORY)

            #Generate individual log files
            path_to_folder = log_path + current_file + '.txt'
            
            with open(path_to_folder, 'w') as file:
                file.write("Output:" + result.stdout+'\n')
                file.write('Error:' + result.stderr+'\n')
                file.write('Subprocess Return Status (0 = good, nonezero = no good):' + str(result.returncode)+'\n')
                file.write('Seed used for this test (if empty, then this was a directed test):' + actual_seed)

    ###############################SECTION 2#################################
    PASSES = 0
    FAILS = 0
    list_of_failed_tests = []
    TARGET1 = 'UVM_ERROR :    0'
    TARGET2 = 'UVM_FATAL :    0'
    TARGET3 = 'Subprocess Return Status (0 = good, nonezero = no good):0'
    for file in actual_results_folder_path.iterdir():
        no_errors = False
        no_fatals = False
        no_return_errors = False
        this_test_passed = False
        failure_reason = "Unknown failure - check individual log"
        with open(file, "r", encoding="utf-8") as log_file:
            for line in log_file:
                if "[SVA_FAIL]" in line:
                    failure_reason = line.split("[SVA_FAIL]", 1)[1].strip()
                if TARGET1 in line:
                    no_errors = True
                if TARGET2 in line:
                    no_fatals = True
                if TARGET3 in line:
                    no_return_errors = True
                if (no_errors and no_fatals and no_return_errors):
                    PASSES += 1
                    this_test_passed = True
                    no_errors = False
                    no_fatals = False
                    no_return_errors = False
        if (not this_test_passed):
            FAILS += 1
            list_of_failed_tests.append(
            f"{file.stem}\n    Reason: {failure_reason}\n")
        else:
            continue

    ###########################SECTION 3####################################
    #Merge the coverage
    coverage_folder = Path(CURRENT_WORKING_DIRECTORY) / actual_individual_coverage_path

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
    ['verilator_coverage','--report','summary',actual_merged_coverage_location],       # Pass arguments as a list to prevent shell injection
    capture_output=True,# Captures both stdout and stderr
    text=True,          # Decodes output from bytes to a string
    check=False,
    cwd = CURRENT_WORKING_DIRECTORY)

    #Pair up tests and seeds together
    seed_summary = "\n".join(
    f"{test}: {seed}"
    for test, seed in zip(list_of_tests, list_of_seeds)
    )

    #Create, Write, and print 'high_level_summary_direct'
    with open(actual_high_level_summary, 'w') as file:
        file.write(f"""====================================TEST RESULTS====================================
Type of Test: {type}
NUMBER OF TESTS PASSED = {PASSES}
NUMBER OF TESTS FAILED = {FAILS}
TESTS FAILED ARE:
{chr(10).join(list_of_failed_tests)}
                
                {summary_result.stdout}
                {summary_result.stderr}
TESTS AND ASSOCIATED SEEDS:
{seed_summary}
=====================================================================================
                """)
        
    with open(actual_high_level_summary, "r", encoding="utf-8") as file:
        print(file.read())