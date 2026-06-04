/* ================================================================
 * polynome.h  –  Représentation des polynômes en liste chaînée
 * ================================================================
 *
 * Un polynôme est une liste chaînée de maillons triée par ordre
 * DÉCROISSANT des exposants.  Chaque maillon = un monôme :
 *     coefficient * X^exposant
 *
 * Le polynôme NUL est représenté par le pointeur NULL.
 *
 * Les champs `general` et `utile` ne servent qu'au ramasse-miettes
 * (Question 7) et sont transparents pour le reste du code.
 * ================================================================ */

#ifndef POLYNOME_H
#define POLYNOME_H

/* Taille du tableau des polynômes "utiles" pour le GC (Q7) */
#define MAX_POLY_UTILE 200

/* ----------------------------------------------------------------
 * Structure d'un maillon (= un monôme)
 * ---------------------------------------------------------------- */
typedef struct Maillon {
    double          coefficient; /* coefficient réel du monôme       */
    int             exposant;    /* exposant (degré) du monôme       */
    struct Maillon *suivant;     /* maillon suivant dans le polynôme */
    struct Maillon *general;     /* chaînage global  (Q7 : GC)       */
    int             utile;       /* marque GC        (Q7)            */
} Maillon;

typedef Maillon *POINTEUR;

/* ----------------------------------------------------------------
 * Variables globales pour le ramasse-miettes (Question 7)
 * ---------------------------------------------------------------- */
extern POINTEUR tousLesMaillons;          /* tête de la liste de TOUS les maillons */
extern POINTEUR polyUtile[MAX_POLY_UTILE];/* polynômes à conserver lors du GC      */
extern int      nbPolyUtile;              /* nombre d'entrées dans polyUtile        */

/* ----------------------------------------------------------------
 * Prototypes des fonctions
 * ---------------------------------------------------------------- */

/* -- Allocation ------------------------------------------------- */
POINTEUR nouveau_maillon(double coeff, int exp);

/* -- Q1 + Q2 + Q4 : analyseur + codage décroissant ------------- */
POINTEUR analyser(const char *s);

/* -- Q3 : affichage --------------------------------------------- */
void afficher(POINTEUR p);

/* -- Q5 : évaluation -------------------------------------------- */
double eval(POINTEUR p, double x);

/* -- Q6 : opérations arithmétiques ------------------------------ */
POINTEUR plus(POINTEUR a, POINTEUR b);
POINTEUR moins(POINTEUR a, POINTEUR b);
POINTEUR fois(POINTEUR a, POINTEUR b);
POINTEUR quotient(POINTEUR a, POINTEUR b, POINTEUR *reste);

/* -- Q7 : gestion mémoire --------------------------------------- */
void enregistrer_poly_utile(POINTEUR p);
void recycler(void);

/* -- Q8 : versions récursives ----------------------------------- */
POINTEUR plus_rec(POINTEUR a, POINTEUR b);
POINTEUR moins_rec(POINTEUR a, POINTEUR b);

#endif /* POLYNOME_H */
