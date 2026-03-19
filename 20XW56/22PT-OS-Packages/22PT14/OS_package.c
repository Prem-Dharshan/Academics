#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

#define MAX_PROCESSES 10
#define MAX_RESOURCES 10

int num_processes;
int num_resources;
int max_resources[MAX_PROCESSES][MAX_RESOURCES];
int allocated_resources[MAX_PROCESSES][MAX_RESOURCES];
int available_resources[MAX_RESOURCES];
bool finished[MAX_PROCESSES];

void get_user_input() {
    printf("Enter the number of processes: ");
    scanf("%d", &num_processes);

    printf("Enter the number of resources: ");
    scanf("%d", &num_resources);

    printf("Enter the maximum resources each process can hold:\n");
    for (int i = 0; i < num_processes; i++) {
        printf("Process %d: ", i);
        for (int j = 0; j < num_resources; j++) {
            scanf("%d", &max_resources[i][j]);
        }
    }

    printf("Enter the resources currently allocated to each process:\n");
    for (int i = 0; i < num_processes; i++) {
        printf("Process %d: ", i);
        for (int j = 0; j < num_resources; j++) {
            scanf("%d", &allocated_resources[i][j]);
        }
    }

    printf("Enter the available resources:\n");
    for (int i = 0; i < num_resources; i++) {
        scanf("%d", &available_resources[i]);
    }
}

bool check_mutual_exclusion_deadlock() {
    printf("\nExecuting Mutual Exclusion...\n");
    bool deadlock_detected = false;
    printf("Processes holding resources:\n");
    for (int i = 0; i < num_processes; i++) {
        for (int j = 0; j < num_resources; j++) {
            if (allocated_resources[i][j] > 0) {
                printf("Process %d is holding resource %d.\n", i, j);
                deadlock_detected = true;
            }
        }
    }
    printf("\nProcesses waiting for resources:\n");
    for (int i = 0; i < num_processes; i++) {
        bool waiting = true;
        for (int j = 0; j < num_resources; j++) {
            if (allocated_resources[i][j] > 0) {
                waiting = false;
                break;
            }
        }
        if (waiting) {
            printf("Process %d is waiting for resources.\n", i);
        }
    }
    return deadlock_detected;
}

bool check_hold_and_wait_deadlock() {
    printf("\nExecuting Hold and Wait...\n");
    bool deadlock_detected = false;
    printf("Processes holding resources:\n");
    for (int i = 0; i < num_processes; i++) {
        bool holds_resource = false;
        for (int j = 0; j < num_resources; j++) {
            if (allocated_resources[i][j] > 0) {
                holds_resource = true;
                printf("Process %d is holding resource %d.\n", i, j);
            }
        }
        if (holds_resource) {
            printf("Processes waiting for resources:\n");
            for (int j = 0; j < num_processes; j++) {
                if (i != j) {
                    bool waits_resource = false;
                    for (int k = 0; k < num_resources; k++) {
                        if (allocated_resources[j][k] > 0) {
                            waits_resource = true;
                            break;
                        }
                    }
                    if (waits_resource) {
                        printf("Process %d is waiting for resources from Process %d.\n", j, i);
                        deadlock_detected = true;
                    }
                }
            }
        }
    }
    return deadlock_detected;
}

bool check_no_preemption_deadlock() {
    printf("\nExecuting Preemption...\n");
    bool deadlock_detected = false;
    printf("Processes holding resources:\n");
    for (int i = 0; i < num_processes; i++) {
        for (int j = 0; j < num_resources; j++) {
            if (allocated_resources[i][j] > 0) {
                printf("Process %d is holding resource %d.\n", i, j);
                deadlock_detected = true;
            }
        }
    }
    printf("\nProcesses waiting for resources:\n");
    for (int i = 0; i < num_processes; i++) {
        bool waiting = true;
        for (int j = 0; j < num_resources; j++) {
            if (allocated_resources[i][j] > 0) {
                waiting = false;
                break;
            }
        }
        if (waiting) {
            printf("Process %d is waiting for resources.\n", i);
        }
    }
    return deadlock_detected;
}

bool check_circular_wait_deadlock() {
    bool visited[MAX_PROCESSES] = {false};
    bool safe_sequence = false;

    for (int i = 0; i < num_processes; i++) {
        if (!visited[i]) {
            int need[MAX_RESOURCES] = {0};
            int work[MAX_RESOURCES];

            for (int j = 0; j < num_resources; j++) {
                work[j] = available_resources[j];
            }

            for (int j = 0; j < num_resources; j++) {
                need[j] = max_resources[i][j] - allocated_resources[i][j];
            }

            bool can_allocate = true;
            for (int j = 0; j < num_resources; j++) {
                if (need[j] > work[j]) {
                    can_allocate = false;
                    break;
                }
            }

            if (can_allocate) {
                visited[i] = true;
                safe_sequence = true;

                for (int j = 0; j < num_resources; j++) {
                    work[j] += allocated_resources[i][j];
                }
                i = -1;
            }
        }
    }

    for (int i = 0; i < num_processes; i++) {
        if (!visited[i]) {
            return true;
        }
    }
    return !safe_sequence;
}

void display_deadlock_details() {
    printf("\nResource Allocation Details:\n");
    for (int i = 0; i < num_processes; i++) {
        printf("Process %d:", i);
        for (int j = 0; j < num_resources; j++) {
            printf(" %d/%d", allocated_resources[i][j], max_resources[i][j]);
        }
        printf("\n");
    }
}

void print_centered(char *text) {
    int length = strlen(text);
    int spaces = (80 - length) / 2;
    for (int i = 0; i < spaces; i++) {
        printf(" ");
    }
    printf("%s\n", text);
}

bool is_safe(int processes[], int work[], int need[][MAX_RESOURCES]) {
    bool finish[num_processes];
    memcpy(finish, finished, sizeof(finished));

    for (int i = 0; i < num_processes; i++) {
        if (!finish[i]) {
            bool can_allocate = true;
            for (int j = 0; j < num_resources; j++) {
                if (need[i][j] > work[j]) {
                    can_allocate = false;
                    break;
                }
            }

            if (can_allocate) {
                for (int j = 0; j < num_resources; j++) {
                    work[j] += allocated_resources[i][j];
                }
                finish[i] = true;
                processes[i] = -1;
                i = -1;
            }
        }
    }

    for (int i = 0; i < num_processes; i++) {
        if (!finish[i]) {
            return false;
        }
    }
    return true;
}

void display_safe_sequence(int processes[]) {
    printf("\nSafe Sequence: ");
    for (int i = 0; i < num_processes; i++) {
        printf("%d ", processes[i]);
    }
    printf("\n");
}

void find_safe_sequence() {
    int work[MAX_RESOURCES];
    memcpy(work, available_resources, sizeof(available_resources));

    int need[num_processes][MAX_RESOURCES];
    for (int i = 0; i < num_processes; i++) {
        for (int j = 0; j < num_resources; j++) {
            need[i][j] = max_resources[i][j] - allocated_resources[i][j];
        }
    }

    int processes[num_processes];
    for (int i = 0; i < num_processes; i++) {
        processes[i] = -1;
    }

    int count = 0;
    while (count < num_processes) {
        bool found = false;
        for (int i = 0; i < num_processes; i++) {
            if (!finished[i]) {
                bool can_allocate = true;
                for (int j = 0; j < num_resources; j++) {
                    if (need[i][j] > work[j]) {
                        can_allocate = false;
                        break;
                    }
                }

                if (can_allocate) {
                    for (int j = 0; j < num_resources; j++) {
                        work[j] += allocated_resources[i][j];
                    }
                    processes[count++] = i;
                    finished[i] = true;
                    found = true;
                }
            }
        }
        if (!found) {
            break;
        }
    }

    if (count < num_processes) {
        printf("\nNo safe sequence exists\n");
    } else {
        printf("\nSafe Sequence: ");
        for (int i = 0; i < num_processes; i++) {
            printf("%d ", processes[i]);
        }
        printf("\n");
    }
}


int main() {
    int choice;

    do {
        system("clear");
        print_centered("Deadlock Detector");
        printf("\nMenu\n");
        printf("1. Detect the overall deadlock in a system\n");
        printf("2. Check for deadlock in each condition separately\n");
        printf("3. Exit\n");
        printf("Enter your choice : ");
        scanf("%d", &choice);

        switch (choice) {
            case 1:
                get_user_input();
                bool deadlock_detected = false;
                if (check_mutual_exclusion_deadlock()) {
                    printf("\nDeadlock detected: Mutual Exclusion condition violated.\n");
                    display_deadlock_details();
                    deadlock_detected = true;
                }
                if (check_hold_and_wait_deadlock()) {
                    printf("\nDeadlock detected: Hold and Wait condition violated.\n");
                    display_deadlock_details();
                    deadlock_detected = true;
                }
                if (check_no_preemption_deadlock()) {
                    printf("\nDeadlock detected: No Preemption condition violated.\n");
                    display_deadlock_details();
                    deadlock_detected = true;
                }
                if (check_circular_wait_deadlock()) {
                    printf("\nDeadlock detected: Circular Wait condition violated.\n");
                    display_deadlock_details();
                    deadlock_detected = true;
                }
                if (!deadlock_detected) {
                    printf("\nNo deadlock detected.\n");
                    find_safe_sequence();
                }
                break;
            case 2:
                do {
                    system("clear");
                    print_centered("Deadlock Detector");
                    printf("\nMenu:\n");
                    printf("1. Simulate Mutual Exclusion Deadlock\n");
                    printf("2. Simulate Hold and Wait Deadlock\n");
                    printf("3. Simulate No Preemption Deadlock\n");
                    printf("4. Simulate Circular Wait Deadlock\n");
                    printf("5. Exit\n");
                    printf("Enter your choice: ");
                    scanf("%d", &choice);

                    switch (choice) {
                        case 1:
                            get_user_input();
                            if (check_mutual_exclusion_deadlock()) {
                                printf("\nDeadlock detected: Mutual Exclusion condition violated.\n");
                                display_deadlock_details();
                            } else {
                                printf("\nNo deadlock detected.\n");
                                find_safe_sequence();
                            }
                            break;
                        case 2:
                            get_user_input();
                            if (check_hold_and_wait_deadlock()) {
                                printf("\nDeadlock detected: Hold and Wait condition violated.\n");
                                display_deadlock_details();
                            } else {
                                printf("\nNo deadlock detected.\n");
                                find_safe_sequence();
                            }
                            break;
                        case 3:
                            get_user_input();
                            if (check_no_preemption_deadlock()) {
                                printf("\nDeadlock detected: No Preemption condition violated.\n");
                                display_deadlock_details();
                            } else {
                                printf("\nNo deadlock detected.\n");
                                find_safe_sequence();
                            }
                            break;
                        case 4:
                            get_user_input();
                            if (check_circular_wait_deadlock()) {
                                printf("\nDeadlock detected: Circular Wait condition violated.\n");
                                display_deadlock_details();
                            } else {
                                printf("\nNo deadlock detected.\n");
                                find_safe_sequence();
                            }
                            break;
                        case 5:
                            printf("\nExiting...\n");
                            break;
                        default:
                            printf("\nInvalid choice. Please try again.\n");
                    }

                    printf("\nPress Enter to continue...");
                    while(getchar() != '\n');
                    getchar();
                } while (choice != 5);
                break;
            case 3:
                printf("\nExiting...\n");
                break;
            default:
                printf("\nInvalid choice. Please try again.\n");
        }
        printf("\nPress Enter to continue...");
        while(getchar() != '\n');
        getchar();
    } while (choice != 3);

    return 0;
}
