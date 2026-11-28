// #include <iostream>
// #include <bits/stdc++.h>
// #include <deque>
// #include <vector>
// #include <pthread.h>
// #include <unistd.h>
// #include <time.h>
// #include <string>

// #define IN_PROGRESS 1
// #define OVER 0

// using namespace std;

// struct Deck{
//     deque<int> cards;
// };

// struct Player{
//     int id;
//     vector<int> hand;
// };

// struct arg_struct{
//     Player* p;
//     Player* q;
//     int next;
// };

// pthread_mutex_t mutexlock;
// pthread_cond_t conds[4];

// void prepare_deck(Deck*&);
// void shuffle_deck(Deck*&);
// void deal(Player* player[], const int);
// void* player_makes_move(void*);
// void print_status(const Player* const player[], const int);
// void print_hand(const Player*);
// void player_discard(Player*&, Deck*&);
// void player_draw(Player*&, Player*&);


// Deck* deck = new Deck;
// int game_status = IN_PROGRESS;
// int ingame[4] = {1, 1, 1, 1};
// int turn = 1;


// int main(){
//     // Use current time as seed for random generator
//     srand(time(0));

//     Player* p1 = new Player;
//     Player* p2 = new Player;
//     Player* p3 = new Player;
//     Player* p4 = new Player;

//     Player* players[4] = {p1, p2, p3, p4};

//     for(int i=0; i<4; i++){
//         players[i]->id= i+1;
//     }

//     pthread_t threads[4];

//     pthread_mutex_init(&mutexlock, NULL);
//     for(int i=0; i<4; i++){
//         conds[i] = PTHREAD_COND_INITIALIZER;
//     }

//     cout << "Shuffling the deck" << endl;
//     prepare_deck(deck);

//     cout << "Dealing the cards" << endl;
//     deal(players, 4);
//     print_status(players, 4);

//     cout << "Players discarding the pairs" << endl;
//     for(int i=0; i<4; i++){
//         player_discard(players[i], deck);
//     }
//     print_status(players, 4);

//     int rc;

//     while(game_status){
//         int ingameCopy[4];

//         for(int i=0; i<4; i++){
//             ingameCopy[i] = ingame[i];
//         }

//         for(int i=0; i<4; i++){
//             if(ingame[i]){
//                 turn = i+1;
//                 break;
//             }
//         }

//         for(int i=0; i<4; i++){
//             if(ingameCopy[i]){
//                 arg_struct* args = new arg_struct;
//                 args->p = players[i];

//                 int j = (i+3)%4;
//                 while(!ingameCopy[j] && j!=i){
//                     j = (j+3)%4;
//                 }
//                 args->q = players[j];

//                 int k = (i+1)%4;
//                 while(!ingameCopy[k] && k!=i){
//                     k = (k+1)%4;
//                 }
//                 args->next = k+1;
                
//                 rc = pthread_create(&threads[i], NULL, player_makes_move, (void *)args);
//                 if(rc){
//                     cout << "[-]ERROR; return code from pthread_create() is" << rc;
//                     exit(-1);
//                 }
//             }
//         }

//         for (int i = 0; i < 4; i++){
//             if(ingameCopy[i]){
//                 if (pthread_join(threads[i], NULL)) {
//                     cout <<  "[-]Error joining thread" << endl;
//                     exit(2);
//                 }
//             }
//         }
//         print_status(players, 4);
//     }

//     for(int i=0; i<4; i++){
//         if(players[i]->hand.size()!=0){
//             cout << "GAME OVER! Player " << i+1 << " loses!" << endl;
//         }
//     }
//     return 0;
// }

// void prepare_deck(Deck*& d){
//     delete d; 
//     d = new Deck;

//     //preparing a 52 deck card (4 suits with 13 cards per suite (1 to 13))
//     for(int i=0; i<4; i++){
//         for(int j=1; j<=13; j++){
//             if(i==3 && j==12) continue;
//             d->cards.push_back(j);
//         }
//     }    
//     shuffle_deck(d);
// }

// void shuffle_deck(Deck*& d){
//     int noOfCards = d->cards.size();
//     int swapWith;
//     for(int i=0; i< noOfCards; i++){
//         swapWith = rand() % noOfCards;
//         iter_swap(d->cards.begin()+i, d->cards.begin() + swapWith);
//     }
// }

// void deal(Player* player[], const int noOfPlayers){
//     int card;
//     while(deck->cards.size() > 0){
//         for(int i=0; i< noOfPlayers && deck->cards.size() > 0; i++){
//             card = deck->cards.front();
//             deck->cards.pop_front();
//             player[i]->hand.push_back(card);
//         }
//     }
// }

// void print_status(const Player* const player[], const int noOfPlayers) {
//    cout << "\n\n____________________Game status____________________" << endl;
//    for (int i = 0; i < noOfPlayers; i++){
//       print_hand(player[i]);
//    }
//    cout << "___________________________________________________\n\n" << endl;
// }


// void print_hand(const Player* p){
//    string e = "PLAYER "; e += to_string(p->id); e+= ": hand ";
//    for (int i = p->hand.size() - 1; i >= 0; i--) {
//       e +=  to_string(p->hand[i]); e += " ";
//    }
//    cout << e << endl;
// }

// void player_draw(Player*& p, Player*& q){
//     if(q->hand.size()>0){
//         string e = "";
//         e += "PLAYER "; e += to_string(p->id); e += ": draws ";
//         if(q->hand.size()==1){
//             int card = q->hand[0];
//             p->hand.push_back(card);
//             e+= to_string(card) + " from PLAYER " + to_string(q->id);
//             q->hand.erase(q->hand.begin());
//             ingame[q->id-1] = 0;
//             e+= "\nPlayer " + to_string(q->id) + " is out";
//             int j, playersInGame=0;

//             for(j=0; j<4; j++){
//                 if(ingame[j] == 1){
//                     playersInGame++;
//                 }
//             }

//             if(playersInGame == 1){
//                 game_status = OVER;
//             }
//         }
//         else{
//             int pos = rand() % q->hand.size();
//             int card = q->hand[pos];
//             p->hand.push_back(card);
//             e+= to_string(card) + " from PLAYER " + to_string(q->id);
//             q->hand.erase(q->hand.begin() + pos);  
//         }
//         cout << e << endl;
//     }
// }

// void player_discard(Player*& p, Deck*& d) {
//     string e = "";
//     e += "PLAYER "; e += to_string(p->id); e += ": discards ";
//     sort(p->hand.begin(), p->hand.end());

//     unsigned int i=0;

//     while(i < p->hand.size()-1 && p->hand.size()!=2){
//         if(p->hand[i] == p->hand[i+1]){
//             e += to_string(p->hand[i]) + " ";
//             p->hand.erase(p->hand.begin()+i);
//             p->hand.erase(p->hand.begin()+i);
//         }
//         else{
//             i++;
//         }
//     }

//     if(p->hand.size() == 2 && p->hand[0] == p->hand[1]){
//         e += to_string(p->hand[0]) + " ";
//         p->hand.erase(p->hand.begin());
//         p->hand.erase(p->hand.begin());
//         ingame[p->id-1] = 0;
//         e+= "\nPlayer " + to_string(p->id) + " is out";
        
//         int j, playersInGame=0;
//         for(j=0; j<4; j++){
//             if(ingame[j] == 1){
//                 playersInGame++;
//             }
//         }

//         if(playersInGame == 1){
//             game_status = OVER;
//         }
//     } 
//     cout << e << endl;
// }

// void* player_makes_move(void* args) {
//     arg_struct * players = (arg_struct *)args;
//     Player* p = players->p;
//     Player* q = players->q;
//     int next = players->next;

//     pthread_mutex_lock(&mutexlock);
//     if(turn != p->id){
//         pthread_cond_wait(&conds[p->id-1], &mutexlock);
//     }

//     if(ingame[p->id-1]){
//         player_draw(p, q);
//         player_discard(p, deck);
//     }
//     turn = next;
//     pthread_cond_signal(&conds[(turn-1)]);
//     pthread_mutex_unlock(&mutexlock);
//     pthread_exit(NULL);
// }







#include <iostream>
#include <bits/stdc++.h>
#include <deque>
#include <vector>
#include <pthread.h>
#include <unistd.h>
#include <time.h>
#include <string>

#define IN_PROGRESS 1
#define OVER 0

using namespace std;

struct Deck{
    deque<int> cards;
};

struct Player{
    int id;
    vector<int> hand;
};

struct arg_struct{
    Player* p;
    Player* q;
    int next;
};

pthread_mutex_t mutexlock;
pthread_cond_t conds[4];

void prepare_deck(Deck*&);
void shuffle_deck(Deck*&);
void deal(Player* player[], const int);
void* player_makes_move(void*);
void print_status(const Player* const player[], const int);
void print_hand(const Player*);
void player_discard(Player*&, Deck*&);
void player_draw(Player*&, Player*&);


Deck* deck = new Deck;
int game_status = IN_PROGRESS;
int ingame[4] = {1, 1, 1, 1};
int turn = 1;


int main(){
    // Use current time as seed for random number generator
    srand(time(0));

    Player* p1 = new Player;
    Player* p2 = new Player;
    Player* p3 = new Player;
    Player* p4 = new Player;

    Player* players[4] = {p1, p2, p3, p4};

    for(int i=0; i<4; i++){
        players[i]->id= i+1;
    }

    pthread_t threads[4];

    pthread_mutex_init(&mutexlock, NULL);
    for(int i=0; i<4; i++){
        conds[i] = PTHREAD_COND_INITIALIZER;
    }

    cout << "Shuffling the deck" << endl;
    prepare_deck(deck);

    cout << "Dealing the cards" << endl;
    deal(players, 4);
    print_status(players, 4);

    cout << "Players discarding the pairs" << endl;
    for(int i=0; i<4; i++){
        player_discard(players[i], deck);
    }
    print_status(players, 4);

    int rc;

    while(game_status){

        int ingameCopy[4];

        for(int i=0; i<4; i++){
            ingameCopy[i] = ingame[i];
        }

        for(int i=0; i<4; i++){
            if(ingame[i]){
                turn = i+1;
                break;
            }
        }

        //creating a thread for each player who is in game for the round
        for(int i=0; i<4; i++){
            if(ingameCopy[i]){
                arg_struct* args = new arg_struct;
                args->p = players[i];

                int j = (i+3)%4;
                while(!ingameCopy[j] && j!=i){
                    j = (j+3)%4;
                }
                args->q = players[j];

                int k = (i+1)%4;
                while(!ingameCopy[k] && k!=i){
                    k = (k+1)%4;
                }
                args->next = k+1;
                
                rc = pthread_create(&threads[i], NULL, player_makes_move, (void *)args);
                if(rc){
                    cout << "[-]ERROR; return code from pthread_create() is" << rc;
                    exit(-1);
                }
            }
        }

        for (int i = 0; i < 4; i++){
            if(ingameCopy[i]){
                if (pthread_join(threads[i], NULL)) {
                    cout <<  "[-]Error joining thread" << endl;
                    exit(2);
                }
            }
        }
        print_status(players, 4);
    }

    for(int i=0; i<4; i++){
        if(players[i]->hand.size()!=0){
            cout << "GAME OVER! Player " << i+1 << " loses!" << endl;
        }
    }

    return 0;
}


//to prepare a 52 deck card (4 suits with 13 cards per suite (1 to 13)) except for one queen i.e. 12.

void prepare_deck(Deck*& d){
    delete d; 
    d = new Deck;

    for(int i=0; i<4; i++){
        for(int j=1; j<=13; j++){
            if(i==3 && j==12) continue; 
            d->cards.push_back(j);
        }
    }    
    shuffle_deck(d);
}


//to shuffle the deck

void shuffle_deck(Deck*& d){
    int noOfCards = d->cards.size();
    int swapWith;
    for(int i=0; i< noOfCards; i++){
        swapWith = rand() % noOfCards;
        iter_swap(d->cards.begin()+i, d->cards.begin() + swapWith);
    }
}



//to deal the cards in the prepared deck to each player until the deck runs out

void deal(Player* player[], const int noOfPlayers){
    int card;
    while(deck->cards.size() > 0){
        for(int i=0; i< noOfPlayers && deck->cards.size() > 0; i++){
            card = deck->cards.front();
            deck->cards.pop_front();
            player[i]->hand.push_back(card);
        }
    }
}


//to show the status of the game.

void print_status(const Player* const player[], const int noOfPlayers) {
   cout << "\n\n_________Game status___________" << endl;
   for (int i = 0; i < noOfPlayers; i++){
      print_hand(player[i]);
   }
   cout << "_______________________________\n\n" << endl;
}


//to show the status of a given player by printing the cards in their hand.

void print_hand(const Player* p){
   string e = "PLAYER "; e += to_string(p->id); e+= ": hand ";
   for (int i = p->hand.size() - 1; i >= 0; i--) {
      e +=  to_string(p->hand[i]); e += " ";
   }
   cout << e << endl;
}


//player p draws a random card from player q
//the card is removed from q's hand and added to p's hand

void player_draw(Player*& p, Player*& q){
    if(q->hand.size()>0){
        string e = "";
        e += "PLAYER "; e += to_string(p->id); e += ": draws ";

        //if the player q has only one card, the same is drawn and player q is out
        if(q->hand.size()==1){
            int card = q->hand[0];
            p->hand.push_back(card);
            e+= to_string(card) + " from PLAYER " + to_string(q->id);
            q->hand.erase(q->hand.begin());
            ingame[q->id-1] = 0;
            e+= "\nPlayer " + to_string(q->id) + " is out";
            int j, playersInGame=0;

            for(j=0; j<4; j++){
                if(ingame[j] == 1){
                    playersInGame++;
                }
            }

            if(playersInGame == 1){
                game_status = OVER;
            }
        }

        //if the player q has more than 1 card, choose a random card to draw
        else{
            int pos = rand() % q->hand.size();
            int card = q->hand[pos];
            p->hand.push_back(card);
            e+= to_string(card) + " from PLAYER " + to_string(q->id);
            q->hand.erase(q->hand.begin() + pos);  
        }
        cout << e << endl;
    }
}


//player discards the pairs from his deck
//If the player has no cards after discarding , they are out

void player_discard(Player*& p, Deck*& d) {
    string e = "";
    e += "PLAYER "; e += to_string(p->id); e += ": discards ";
    sort(p->hand.begin(), p->hand.end());

    unsigned int i=0;

    while(i < p->hand.size()-1 && p->hand.size()!=2){
        if(p->hand[i] == p->hand[i+1]){
            e += to_string(p->hand[i]) + " ";
            p->hand.erase(p->hand.begin()+i);
            p->hand.erase(p->hand.begin()+i);
        }
        else{
            i++;
        }
    }

    if(p->hand.size() == 2 && p->hand[0] == p->hand[1]){
        e += to_string(p->hand[0]) + " ";
        p->hand.erase(p->hand.begin());
        p->hand.erase(p->hand.begin());
        ingame[p->id-1] = 0;
        e+= "\nPlayer " + to_string(p->id) + " is out";
        
        int j, playersInGame=0;
        for(j=0; j<4; j++){
            if(ingame[j] == 1){
                playersInGame++;
            }
        }

        if(playersInGame == 1){
            game_status = OVER;
        }
    } 
    cout << e << endl;
}

void* player_makes_move(void* args) {
    arg_struct * players = (arg_struct *)args;
    Player* p = players->p;
    Player* q = players->q;
    int next = players->next;

    pthread_mutex_lock(&mutexlock);

    //if it is not the players turn wait on the condition
    if(turn != p->id){
        pthread_cond_wait(&conds[p->id-1], &mutexlock);
    }

    if(ingame[p->id-1]){
        player_draw(p, q);
        player_discard(p, deck);
    }

    turn = next;

    //signal the next player for their turn
    pthread_cond_signal(&conds[(turn-1)]);

    pthread_mutex_unlock(&mutexlock);

    pthread_exit(NULL);
}