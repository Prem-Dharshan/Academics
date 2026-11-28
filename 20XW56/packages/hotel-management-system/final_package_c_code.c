#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <semaphore.h>
#include <unistd.h>
#include <string.h>
#define MAX_ROOMS 10
#define MAX_RESERVATIONS 100



typedef struct {
    int reservation_id;
    int room_number;
    int guest_id;
} Reservation;



Reservation reservations[MAX_RESERVATIONS];
int num_reservations = 0;



typedef struct {
    int room_number;
    int occupancy_status; //0 = vacant ; 1 = occupied
} Room;



Room rooms[MAX_ROOMS];
sem_t sem_mutex;



void add_reservation(int room_number, int guest_id);



void display_room_status() {
    printf("Room Status:\n");
    for (int i = 0; i < MAX_ROOMS; i++) {
        printf("Room %d: %s\n", rooms[i].room_number, (rooms[i].occupancy_status == 1 ? "Occupied" : "Vacant"));
    }
}



void *book_room(void *arg) {
    sem_wait(&sem_mutex); // Lock critical section
    printf("Booking a room...\n");
    int guest_id = *((int *)arg); // Assume the guest ID is passed as the argument to the thread
    for (int i = 0; i < MAX_ROOMS; i++) {
        if (rooms[i].occupancy_status == 0) {
            rooms[i].occupancy_status = 1;
            add_reservation(rooms[i].room_number, guest_id);
            break;
        }
    }

    sem_post(&sem_mutex); // Unlock critical section
    pthread_exit(NULL);
}



void *check_out(void *arg) {
    int guest_id = *((int *)arg);
    int guest_found = 0;
    sem_wait(&sem_mutex); // Lock critical section
    for (int i = 0; i < num_reservations; i++) {
        if (reservations[i].guest_id == guest_id) {
            guest_found = 1;
            int room_number = reservations[i].room_number;
            for (int j = 0; j < MAX_ROOMS; j++) {
                if (rooms[j].room_number == room_number) {
                    rooms[j].occupancy_status = 0;
                    break;
                }
            }
            printf("Guest checked out from room %d.\n", room_number);
            break;
        }
    }

    sem_post(&sem_mutex); // Unlock critical section
    if (!guest_found) {
        printf("Invalid guest ID. Please try again.\n");
    }
    pthread_exit(NULL);
}



void guest_feedback() {
    printf("Enter guest ID: ");
    int guest_id;
    scanf("%d", &guest_id);

    int found = 0;
    for (int i = 0; i < num_reservations; i++) {
        if (reservations[i].guest_id == guest_id) {
            found = 1;
            break;
        }
    }

    if (!found) {
        printf("Guest ID invalid. Please try again.\n");
        return;
    }

    printf("Please provide your feedback:\n");
    char feedback[101];  // Assuming feedback can be up to 100 characters
    getchar(); // consume the newline character
    fgets(feedback, sizeof(feedback), stdin);
    printf("Thank you for your feedback!\n");
    printf("------------------------------------------------------------------------------------------------------\n");
    printf("Guest                                                                |                  Feedback\n");
    printf("------------------------------------------------------------------------------------------------------\n");
    printf("Guest %d                                                             |                  %s", guest_id, feedback);
    printf("------------------------------------------------------------------------------------------------------\n");

    // Append the feedback to feedback.txt
    FILE *file = fopen("feedback.txt", "a"); // Open file in append mode
    if (file == NULL) {
        printf("Error opening file!\n");
        return;
    }

    fprintf(file, "Guest %d: %s", guest_id, feedback);
    fclose(file);
}



// Define a structure for staff members
typedef struct {
    int id;
    char name[50];
    char position[50];
} Staff;



void staff_management() {
    #define MAX_STAFF 100
    Staff staff[MAX_STAFF];
    int num_staff = 0;

    int choice, id;
    char input[100];

    printf("Staff management module:\n");

    do {
        printf("\nEnter your choice:\n");
        printf("1. Add staff member\n");
        printf("2. Display staff members\n");
        printf("3. Remove staff member\n");
        printf("4. Exit staff management\n");

        printf("\nEnter your choice: ");
        fgets(input, sizeof(input), stdin);
        choice = atoi(input);

        switch (choice) {
            case 1: {
                printf("Adding a new staff member:\n");

                // Assuming staff ID is automatically generated
                staff[num_staff].id = num_staff + 1;

                printf("Enter staff name: ");
                fgets(staff[num_staff].name, sizeof(staff[num_staff].name), stdin);

                printf("Enter staff position: ");
                fgets(staff[num_staff].position, sizeof(staff[num_staff].position), stdin);

                // Increment the number of staff members
                num_staff++;
                break;
            }
            case 2: {
                printf("Staff Members:\n");
                if (num_staff == 0) {
                    printf("No staff members to display.\n");
                } else {
                    for (int i = 0; i < num_staff; i++) {
                        printf("ID: %d, Name: %s, Position: %s\n", staff[i].id, staff[i].name, staff[i].position);
                    }
                }
                break;
            }
            case 3: {
                printf("Enter ID of staff member to remove: ");
                fgets(input, sizeof(input), stdin);
                id = atoi(input);

                int found = 0;
                for (int i = 0; i < num_staff; i++) {
                    if (staff[i].id == id) {
                        found = 1;
                        // Shift elements to remove the staff member
                        for (int j = i; j < num_staff - 1; j++) {
                            staff[j] = staff[j + 1];
                        }
                        num_staff--;
                        printf("Staff member with ID %d removed.\n", id);
                        break;
                    }
                }
                if (!found) {
                    printf("Staff member with ID %d not found.\n", id);
                }
                break;
            }
            case 4:
                printf("Exiting staff management...\n");
                break;
            default:
                printf("Invalid choice. Please try again.\n");
                break;
        }
    } while (choice != 4);
}



void reservation_management() {
    int choice, room_number, guest_id;
    char input[100];

    printf("Reservation management module:\n");

    do {
        printf("\nEnter your choice:\n");
        printf("1. Add reservation\n");
        printf("2. Display reservations\n");
        printf("3. Cancel reservation\n");
        printf("4. Exit reservation management\n");

        printf("\nEnter your choice: ");
        fgets(input, sizeof(input), stdin);
        choice = atoi(input);

        switch (choice) {
            case 1: {
                printf("Enter room number: ");
                fgets(input, sizeof(input), stdin);
                room_number = atoi(input);

                if (room_number < 1 || room_number > MAX_ROOMS) {
                    printf("Invalid room number. Please enter a valid room number.\n");
                    break;
                }

                printf("Enter guest ID: ");
                fgets(input, sizeof(input), stdin);
                guest_id = atoi(input);

                // Check for duplicate guest ID
                int duplicate = 0;
                for (int i = 0; i < num_reservations; i++) {
                    if (reservations[i].guest_id == guest_id) {
                        duplicate = 1;
                        printf("Guest ID already exists. Please choose another guest ID.\n");
                        break;
                    }
                }
                if (!duplicate) {
                    add_reservation(room_number, guest_id);
                }
                break;
            }
            case 2: {
                printf("Reservations:\n");
                if (num_reservations == 0) {
                    printf("No reservations to display.\n");
                } else {
                    for (int i = 0; i < num_reservations; i++) {
                        printf("Reservation ID: %d, Room Number: %d, Guest ID: %d\n", reservations[i].reservation_id, reservations[i].room_number, reservat>                    }
                }
                break;
            }
            case 3: {
                printf("Enter reservation ID to cancel: ");
                fgets(input, sizeof(input), stdin);
                int reservation_id = atoi(input);
                int found = 0;
                for (int i = 0; i < num_reservations; i++) {
                    if (reservations[i].reservation_id == reservation_id) {
                        // Mark the corresponding room as vacant
                        for (int j = 0; j < MAX_ROOMS; j++) {
                            if (rooms[j].room_number == reservations[i].room_number) {
                                rooms[j].occupancy_status = 0;
                                break;
                            }
                        }
                        // Shift elements to remove the reservation
                        for (int j = i; j < num_reservations - 1; j++) {
                            reservations[j] = reservations[j + 1];
                        }
                        num_reservations--;
                        printf("Reservation with ID %d canceled.\n", reservation_id);
                        found = 1;
                        break;
                    }
                }
                if (!found) {
                    printf("Reservation with ID %d not found.\n", reservation_id);
                }
                break;
            }
            case 4:
                printf("Exiting reservation management...\n");
                break;
            default:
                printf("Invalid choice. Please try again.\n");
                break;
        }
    } while (choice != 4);
}



void add_reservation(int room_number, int guest_id) {
    if (num_reservations < MAX_RESERVATIONS) {
        reservations[num_reservations].reservation_id = num_reservations + 1;
        reservations[num_reservations].room_number = room_number;
        reservations[num_reservations].guest_id = guest_id;
        num_reservations++;

        // Mark the room as occupied
        for (int i = 0; i < MAX_ROOMS; i++) {
            if (rooms[i].room_number == room_number) {
                rooms[i].occupancy_status = 1;
                break;
            }
        }

        printf("Reservation added successfully.\n");
    } else {
        printf("Maximum number of reservations reached.\n");
    }
}



void main_menu() {
    int choice;
    char input[100];

    printf("Welcome to Hotel Management System\n");

    do {
        printf("\nEnter your choice:\n");
        printf("1. Check out\n");
        printf("2. Display room status\n");
        printf("3. Guest feedback\n");
        printf("4. Staff management\n");
        printf("5. Reservation management\n");
        printf("6. Display feedback forms of all customers. \n");
        printf("7. Exit\n");

        printf("\nEnter your choice: ");
        fgets(input, sizeof(input), stdin);
        choice = atoi(input);

        switch (choice) {
            case 1: {
                printf("Enter guest ID to check out: ");
                fgets(input, sizeof(input), stdin);
                int guest_id = atoi(input);
                pthread_t tid;
                pthread_create(&tid, NULL, check_out, &guest_id);
                break;
            }
            case 2:
                display_room_status();
                break;
            case 3:
                guest_feedback();
                break;
            case 4:
                staff_management();
                break;
            case 5:
                reservation_management();
                break;
            case 6:
                FILE *file = fopen("feedback.txt", "r");
                if (file == NULL) {
                        printf("Error opening file!\n");
                        break;
                }
                char line[256];
                printf("Contents of feedback.txt:\n");
                while (fgets(line, sizeof(line), file)) {
                        printf("%s", line);
                }
                printf("\n");
                fclose(file);
                break;
            case 7:
                printf("Exiting...\n");
                break;
            default:
                printf("Invalid choice. Please try again.\n");
                break;
        }
    } while (choice != 7);
}



int main() {
    sem_init(&sem_mutex, 0, 1);
    for (int i = 0; i < MAX_ROOMS; i++) {
        rooms[i].room_number = i + 1;
        rooms[i].occupancy_status = 0; // Mark all rooms as vacant initially
    }

    main_menu();
    sem_destroy(&sem_mutex);
    return 0;
}
