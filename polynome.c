/* ================================================================
 * polynome.c  –  Implémentation complète (Questions 1 à 8)
 * ================================================================ */

#include "polynome.h"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

/* ================================================================
 *  VARIABLES GLOBALES  (Question 7 : ramasse-miettes)
 * ================================================================
 *
 *  tousLesMaillons : liste chaînée de TOUS les maillons jamais
 *                   alloués, reliés par le champ `general`.
 *  polyUtile[]     : tableau des pointeurs vers les polynômes
 *                   "vivants" (utiles) ; l'appelant y enregistre
 *                   ses polynômes via enregistrer_poly_utile().
 *  nbPolyUtile     : nombre d'entrées valides dans polyUtile[].
 * ================================================================ */
POINTEUR tousLesMaillons          = NULL;
POINTEUR polyUtile[MAX_POLY_UTILE];
int      nbPolyUtile              = 0;


/* ================================================================
 *  ALLOCATION D'UN MAILLON
 * ================================================================
 *
 *  Crée un maillon (coefficient, exposant), l'insère EN TÊTE de
 *  tousLesMaillons (chaîne GC) et retourne son adresse.
 * ================================================================ */
POINTEUR nouveau_maillon(double coeff, int exp)
{
    POINTEUR m = (POINTEUR)malloc(sizeof(Maillon));
    if (m == NULL) {
        fprintf(stderr, "ERREUR : malloc a échoué\n");
        exit(EXIT_FAILURE);
    }
    m->coefficient = coeff;
    m->exposant    = exp;
    m->suivant     = NULL;
    m->utile       = 0;

    /* Enregistrement dans la liste globale du GC */
    m->general      = tousLesMaillons;
    tousLesMaillons = m;

    return m;
}


/* ================================================================
 *  INSERTION EN ORDRE DÉCROISSANT  (Question 4)
 * ================================================================
 *
 *  Insère un nouveau monôme (coeff, exp) dans `liste` en
 *  respectant l'ordre décroissant des exposants.
 *  Les termes nuls (coeff == 0) sont ignorés.
 *  Retourne la nouvelle tête de liste.
 * ================================================================ */
static POINTEUR inserer_decroissant(POINTEUR liste, double coeff, int exp)
{
    if (coeff == 0.0) return liste;      /* ignorer les termes nuls */

    POINTEUR m = nouveau_maillon(coeff, exp);

    /* Insertion en tête si liste vide ou exposant plus grand */
    if (liste == NULL || exp > liste->exposant) {
        m->suivant = liste;
        return m;
    }

    /* Trouver la position d'insertion */
    POINTEUR p = liste;
    while (p->suivant != NULL && p->suivant->exposant >= exp)
        p = p->suivant;

    m->suivant  = p->suivant;
    p->suivant  = m;
    return liste;
}


/* ================================================================
 *  ANALYSEUR SYNTAXIQUE  (Question 1)  +  CODAGE  (Questions 2 & 4)
 * ================================================================
 *
 *  Grammaire :
 *    polynôme   → [ '-' ] monôme { ( '+' | '-' ) monôme }
 *    monôme     → nombre '*' xpuissance | xpuissance | nombre
 *    xpuissance → 'X' | 'X' '^' naturel
 *    naturel    → chiffre { chiffre }
 *    nombre     → naturel [ '.' { chiffre } ]
 *    chiffre    → '0' | '1' | ... | '9'
 *
 *  L'analyseur lit la chaîne caractère par caractère (cc = caractère
 *  courant) et construit simultanément la liste chaînée triée.
 *  Toute erreur syntaxique déclenche un message et arrête le programme.
 * ================================================================ */

static const char *input; /* chaîne analysée             */
static int         idx;   /* indice du caractère courant */
static char        cc;    /* caractère courant           */

/* Avancer d'un caractère dans la chaîne */
static void avancer(void)
{
    if (cc != '\0') {
        idx++;
        cc = input[idx];
    }
}

/* Sauter les espaces et tabulations */
static void ignorer_espaces(void)
{
    while (cc == ' ' || cc == '\t')
        avancer();
}

/* Signaler une erreur syntaxique et arrêter */
static void erreur(const char *msg)
{
    fprintf(stderr, "ERREUR SYNTAXIQUE à la position %d : %s", idx, msg);
    if (cc != '\0')
        fprintf(stderr, " (caractère '%c' inattendu)", cc);
    else
        fprintf(stderr, " (fin de chaîne inattendue)");
    fprintf(stderr, "\n");
    exit(EXIT_FAILURE);
}

static int est_chiffre(char c)
{
    return c >= '0' && c <= '9';
}

/* ----------------------------------------------------------------
 * naturel → chiffre { chiffre }
 * Lit un entier positif et le retourne.
 * ---------------------------------------------------------------- */
static int parse_naturel(void)
{
    if (!est_chiffre(cc))
        erreur("chiffre attendu");

    int n = 0;
    while (est_chiffre(cc)) {
        n = n * 10 + (cc - '0');
        avancer();
    }
    ignorer_espaces();
    return n;
}

/* ----------------------------------------------------------------
 * nombre → naturel [ '.' { chiffre } ]
 * Lit un nombre réel positif (ex : 4, 4.5, 123.0).
 * ---------------------------------------------------------------- */
static double parse_nombre(void)
{
    double result  = (double)parse_naturel(); /* partie entière */
    ignorer_espaces();

    if (cc == '.') {
        avancer();            /* consommer '.' */
        double facteur = 0.1;
        while (est_chiffre(cc)) {
            result += (cc - '0') * facteur;
            facteur *= 0.1;
            avancer();
        }
        ignorer_espaces();
    }
    return result;
}

/* ----------------------------------------------------------------
 * xpuissance → 'X' | 'X' '^' naturel
 * Lit une puissance de X et retourne l'exposant.
 * ---------------------------------------------------------------- */
static int parse_xpuissance(void)
{
    if (cc != 'X')
        erreur("'X' attendu");
    avancer();            /* consommer 'X' */
    ignorer_espaces();

    if (cc == '^') {
        avancer();        /* consommer '^' */
        ignorer_espaces();
        return parse_naturel();
    }
    return 1;             /* X seul = X^1 */
}

/* ----------------------------------------------------------------
 * monôme → nombre '*' xpuissance | xpuissance | nombre
 * Remplit *coeff et *exp avec le monôme lu.
 * ---------------------------------------------------------------- */
static void parse_monome(double *coeff, int *exp)
{
    ignorer_espaces();

    if (cc == 'X') {
        /* Cas : xpuissance seule, coefficient implicite = 1 */
        *coeff = 1.0;
        *exp   = parse_xpuissance();

    } else if (est_chiffre(cc)) {
        double n = parse_nombre();
        ignorer_espaces();

        if (cc == '*') {
            /* Cas : nombre '*' xpuissance  (ex : 4.5 * X^5) */
            avancer();    /* consommer '*' */
            ignorer_espaces();
            *coeff = n;
            *exp   = parse_xpuissance();
        } else {
            /* Cas : nombre seul (terme constant, ex : 123.0) */
            *coeff = n;
            *exp   = 0;
        }
    } else {
        erreur("monôme attendu (commence par 'X' ou un chiffre)");
    }
}

/* ----------------------------------------------------------------
 * polynôme → [ '-' ] monôme { ( '+' | '-' ) monôme }
 *
 * Analyse la chaîne s et construit la liste chaînée du polynôme
 * triée par ordre décroissant des degrés.
 * ---------------------------------------------------------------- */
POINTEUR analyser(const char *s)
{
    /* Initialisation de l'analyseur */
    input = s;
    idx   = 0;
    cc    = input[0];

    POINTEUR result = NULL;
    double   signe  = 1.0;
    double   coeff;
    int      exp;

    ignorer_espaces();

    /* Signe initial optionnel devant le premier monôme */
    if (cc == '-') {
        signe = -1.0;
        avancer();
        ignorer_espaces();
    }

    /* Premier monôme (obligatoire selon la grammaire) */
    parse_monome(&coeff, &exp);
    result = inserer_decroissant(result, signe * coeff, exp);

    /* Monômes suivants séparés par '+' ou '-' */
    ignorer_espaces();
    while (cc == '+' || cc == '-') {
        signe = (cc == '+') ? 1.0 : -1.0;
        avancer();
        ignorer_espaces();
        parse_monome(&coeff, &exp);
        result = inserer_decroissant(result, signe * coeff, exp);
        ignorer_espaces();
    }

    /* Vérification : toute la chaîne doit avoir été consommée */
    if (cc != '\0')
        erreur("fin de chaîne attendue");

    return result;
}


/* ================================================================
 *  QUESTION 3 : AFFICHAGE
 * ================================================================
 *
 *  Affiche le polynôme sous forme lisible, par exemple :
 *    -4.5*X^5 + 2*X^4 + X^3 - X + 123
 *
 *  Conventions :
 *    - coefficient 1 ou -1 sur un X : on n'écrit pas le coefficient
 *    - exposant 1 : on écrit X et non X^1
 *    - exposant 0 : on n'écrit pas X
 * ================================================================ */
void afficher(POINTEUR p)
{
    if (p == NULL) {
        printf("0");
        return;
    }

    int premier = 1;
    while (p != NULL) {
        double c  = p->coefficient;
        int    e  = p->exposant;
        double ac = fabs(c);   /* valeur absolue du coefficient */

        /* Séparateur ou signe initial */
        if (premier) {
            if (c < 0) printf("-");
            premier = 0;
        } else {
            printf(c >= 0 ? " + " : " - ");
        }

        /* Partie coefficient * X^e */
        if (e == 0) {
            /* Terme constant : afficher juste le nombre */
            printf("%.6g", ac);
        } else if (e == 1) {
            /* Exposant 1 : écrire X ou coeff*X */
            if (ac == 1.0) printf("X");
            else           printf("%.6g*X", ac);
        } else {
            /* Exposant général */
            if (ac == 1.0) printf("X^%d", e);
            else           printf("%.6g*X^%d", ac, e);
        }

        p = p->suivant;
    }
}


/* ================================================================
 *  QUESTION 5 : ÉVALUATION
 * ================================================================
 *
 *  Calcule la valeur du polynôme p en x.
 *  On utilise la formule directe : Σ coeff_i * x^exp_i
 * ================================================================ */
double eval(POINTEUR p, double x)
{
    double result = 0.0;
    while (p != NULL) {
        result += p->coefficient * pow(x, (double)p->exposant);
        p = p->suivant;
    }
    return result;
}


/* ================================================================
 *  QUESTION 6 : OPÉRATIONS ARITHMÉTIQUES
 * ================================================================
 *
 *  Règles appliquées :
 *   - On n'ANALYSE JAMAIS un polynôme passé en argument
 *     (on crée toujours de nouveaux maillons).
 *   - Les maillons de coefficient nul ne sont pas créés.
 * ================================================================ */

/* Ajouter un terme en queue d'une liste en cours de construction.
   Utilisation interne : *tete/*queue forment la liste bâtie. */
static void ajouter_fin(POINTEUR *tete, POINTEUR *queue,
                        double coeff, int exp)
{
    if (coeff == 0.0) return;
    POINTEUR m = nouveau_maillon(coeff, exp);
    if (*tete == NULL) { *tete = *queue = m; }
    else               { (*queue)->suivant = m; *queue = m; }
}

/* ----------------------------------------------------------------
 *  ADDITION  :  result = a + b
 *
 *  a et b sont triés par exposant décroissant.
 *  On les fusionne comme dans un tri-fusion :
 *  on prend toujours le monôme de plus grand exposant.
 *  Si les exposants sont égaux, on additionne les coefficients.
 * ---------------------------------------------------------------- */
POINTEUR plus(POINTEUR a, POINTEUR b)
{
    POINTEUR tete = NULL, queue = NULL;

    while (a != NULL || b != NULL) {
        double coeff;
        int    exp;

        if (a == NULL) {
            /* Il ne reste que des termes de b */
            coeff = b->coefficient; exp = b->exposant; b = b->suivant;

        } else if (b == NULL) {
            /* Il ne reste que des termes de a */
            coeff = a->coefficient; exp = a->exposant; a = a->suivant;

        } else if (a->exposant > b->exposant) {
            coeff = a->coefficient; exp = a->exposant; a = a->suivant;

        } else if (b->exposant > a->exposant) {
            coeff = b->coefficient; exp = b->exposant; b = b->suivant;

        } else {
            /* Même exposant : sommer les coefficients */
            coeff = a->coefficient + b->coefficient;
            exp   = a->exposant;
            a = a->suivant; b = b->suivant;
        }

        ajouter_fin(&tete, &queue, coeff, exp);
    }
    return tete;
}

/* ----------------------------------------------------------------
 *  SOUSTRACTION  :  result = a - b
 *
 *  Même logique que l'addition, mais on soustrait les coefficients
 *  et on prend l'opposé des termes de b quand a est épuisé.
 * ---------------------------------------------------------------- */
POINTEUR moins(POINTEUR a, POINTEUR b)
{
    POINTEUR tete = NULL, queue = NULL;

    while (a != NULL || b != NULL) {
        double coeff;
        int    exp;

        if (a == NULL) {
            coeff = -b->coefficient; exp = b->exposant; b = b->suivant;

        } else if (b == NULL) {
            coeff = a->coefficient; exp = a->exposant; a = a->suivant;

        } else if (a->exposant > b->exposant) {
            coeff = a->coefficient; exp = a->exposant; a = a->suivant;

        } else if (b->exposant > a->exposant) {
            coeff = -b->coefficient; exp = b->exposant; b = b->suivant;

        } else {
            coeff = a->coefficient - b->coefficient;
            exp   = a->exposant;
            a = a->suivant; b = b->suivant;
        }

        ajouter_fin(&tete, &queue, coeff, exp);
    }
    return tete;
}

/* ----------------------------------------------------------------
 *  MULTIPLICATION  :  result = a * b
 *
 *  Approche : pour chaque terme de a, on le multiplie par TOUS les
 *  termes de b (boucle imbriquée), puis on accumule dans result
 *  via plus().  Cette approche exploite directement la linéarité
 *  de la multiplication et correspond à la formule de l'énoncé :
 *
 *    P_n × Q_m = (a·X^n + P_{n-1}) × (b·X^m + Q_{m-1})
 *              = a·b·X^{n+m}  +  a·X^n × Q_{m-1}  +  P_{n-1} × Q_m
 *
 *  déroulée itérativement.
 * ---------------------------------------------------------------- */
POINTEUR fois(POINTEUR a, POINTEUR b)
{
    if (a == NULL || b == NULL) return NULL;

    POINTEUR result = NULL;

    for (POINTEUR pa = a; pa != NULL; pa = pa->suivant) {
        /* Construire pa × b */
        POINTEUR prod = NULL, q_prod = NULL;
        for (POINTEUR pb = b; pb != NULL; pb = pb->suivant) {
            ajouter_fin(&prod, &q_prod,
                        pa->coefficient * pb->coefficient,
                        pa->exposant    + pb->exposant);
        }
        /* Accumuler dans result */
        POINTEUR nouveau_result = plus(result, prod);
        result = nouveau_result;
    }
    return result;
}

/* ----------------------------------------------------------------
 *  DIVISION EUCLIDIENNE  :  quotient + reste
 *
 *  Algorithme de la division polynomiale :
 *    Tant que deg(r) >= deg(b) :
 *      1. Calculer le terme dominant t = (r[0].coeff / b[0].coeff)
 *                                       * X^(deg(r) - deg(b))
 *      2. q  ←  q + t
 *      3. r  ←  r - t * b
 *    Fin  → quotient = q, reste = r
 *
 *  Précondition : b != NULL (non nul).
 * ---------------------------------------------------------------- */
POINTEUR quotient(POINTEUR a, POINTEUR b, POINTEUR *reste)
{
    if (b == NULL) {
        fprintf(stderr, "ERREUR : division par le polynôme nul\n");
        exit(EXIT_FAILURE);
    }

    POINTEUR q       = NULL;
    POINTEUR q_queue = NULL;

    /* r commence comme une copie de a (plus(a, NULL) recopie a) */
    POINTEUR r = plus(a, NULL);

    while (r != NULL && r->exposant >= b->exposant) {
        /* Terme dominant du quotient */
        double coeff_t = r->coefficient / b->coefficient;
        int    exp_t   = r->exposant    - b->exposant;

        /* Ajouter ce terme au quotient */
        ajouter_fin(&q, &q_queue, coeff_t, exp_t);

        /* Construire t * b  (multiplication d'un monôme par b) */
        POINTEUR t_fois_b = NULL, tfb_queue = NULL;
        for (POINTEUR pb = b; pb != NULL; pb = pb->suivant) {
            ajouter_fin(&t_fois_b, &tfb_queue,
                        coeff_t * pb->coefficient,
                        exp_t   + pb->exposant);
        }

        /* r ← r - t*b  (le terme dominant de r doit s'annuler) */
        POINTEUR new_r = moins(r, t_fois_b);
        r = new_r;
    }

    *reste = r;
    return q;
}


/* ================================================================
 *  QUESTION 7 : RAMASSE-MIETTES (Garbage Collector)
 * ================================================================
 *
 *  Fonctionnement en deux phases :
 *
 *  Phase 1 – Marquage :
 *    Pour chaque polynôme enregistré dans polyUtile[], on parcourt
 *    sa liste chaînée (champ `suivant`) et on met utile = 1.
 *
 *  Phase 2 – Balayage :
 *    On parcourt tousLesMaillons (champ `general`).
 *    - Maillon marqué (utile=1) : on le GARDE, on efface la marque.
 *    - Maillon non marqué      : on le LIBÈRE (free).
 *
 *  Le résultat est que tousLesMaillons ne contient plus que les
 *  maillons appartenant aux polynômes utiles.
 * ================================================================ */

/* Enregistrer un polynôme comme "utile" (à appeler avant recycler) */
void enregistrer_poly_utile(POINTEUR p)
{
    if (nbPolyUtile < MAX_POLY_UTILE) {
        polyUtile[nbPolyUtile++] = p;
    } else {
        fprintf(stderr, "AVERTISSEMENT : polyUtile[] est plein\n");
    }
}

/* Recycler la mémoire */
void recycler(void)
{
    /* ----- Phase 1 : marquer les maillons utiles ----- */
    for (int i = 0; i < nbPolyUtile; i++) {
        POINTEUR p = polyUtile[i];
        while (p != NULL) {
            p->utile = 1;   /* marquer ce maillon comme utile */
            p = p->suivant;
        }
    }

    /* ----- Phase 2 : libérer les non-marqués, reconstruire la liste ----- */
    POINTEUR nouvelle_liste = NULL;
    POINTEUR courant        = tousLesMaillons;

    while (courant != NULL) {
        POINTEUR suivant_general = courant->general; /* sauvegarder avant free */

        if (courant->utile) {
            /* Maillon utile : conserver, effacer la marque */
            courant->utile   = 0;
            courant->general = nouvelle_liste;
            nouvelle_liste   = courant;
        } else {
            /* Maillon inutile : libérer */
            free(courant);
        }

        courant = suivant_general;
    }

    tousLesMaillons = nouvelle_liste;

    /* Vider le tableau pour la prochaine session GC */
    nbPolyUtile = 0;
}


/* ================================================================
 *  QUESTION 8 : VERSIONS RÉCURSIVES DE plus ET moins
 * ================================================================
 *
 *  Idée : traiter les deux listes (triées par exposant décroissant)
 *  comme dans un tri-fusion récursif.
 *
 *  Cas de base :
 *    plus_rec(NULL, NULL) = NULL
 *    plus_rec(NULL, b)    = copie de b
 *    plus_rec(a,    NULL) = copie de a
 *
 *  Cas inductif :
 *    On compare les têtes et on avance dans la liste dont
 *    l'exposant est le plus grand (ou les deux si égaux).
 * ================================================================ */

POINTEUR plus_rec(POINTEUR a, POINTEUR b)
{
    /* Cas de base */
    if (a == NULL && b == NULL) return NULL;

    if (a == NULL) {
        /* Copier b */
        POINTEUR m  = nouveau_maillon(b->coefficient, b->exposant);
        m->suivant  = plus_rec(NULL, b->suivant);
        return m;
    }

    if (b == NULL) {
        /* Copier a */
        POINTEUR m  = nouveau_maillon(a->coefficient, a->exposant);
        m->suivant  = plus_rec(a->suivant, NULL);
        return m;
    }

    /* Cas inductif : deux listes non vides */
    if (a->exposant > b->exposant) {
        /* Le terme de a a l'exposant le plus grand */
        POINTEUR m  = nouveau_maillon(a->coefficient, a->exposant);
        m->suivant  = plus_rec(a->suivant, b);
        return m;

    } else if (b->exposant > a->exposant) {
        /* Le terme de b a l'exposant le plus grand */
        POINTEUR m  = nouveau_maillon(b->coefficient, b->exposant);
        m->suivant  = plus_rec(a, b->suivant);
        return m;

    } else {
        /* Même exposant : additionner les coefficients */
        double coeff = a->coefficient + b->coefficient;
        if (coeff == 0.0)
            return plus_rec(a->suivant, b->suivant); /* terme nul : sauter */
        POINTEUR m  = nouveau_maillon(coeff, a->exposant);
        m->suivant  = plus_rec(a->suivant, b->suivant);
        return m;
    }
}

POINTEUR moins_rec(POINTEUR a, POINTEUR b)
{
    if (a == NULL && b == NULL) return NULL;

    if (b == NULL) {
        POINTEUR m  = nouveau_maillon(a->coefficient, a->exposant);
        m->suivant  = moins_rec(a->suivant, NULL);
        return m;
    }

    if (a == NULL) {
        /* Inverser le signe des termes de b */
        POINTEUR m  = nouveau_maillon(-b->coefficient, b->exposant);
        m->suivant  = moins_rec(NULL, b->suivant);
        return m;
    }

    if (a->exposant > b->exposant) {
        POINTEUR m  = nouveau_maillon(a->coefficient, a->exposant);
        m->suivant  = moins_rec(a->suivant, b);
        return m;

    } else if (b->exposant > a->exposant) {
        POINTEUR m  = nouveau_maillon(-b->coefficient, b->exposant);
        m->suivant  = moins_rec(a, b->suivant);
        return m;

    } else {
        double coeff = a->coefficient - b->coefficient;
        if (coeff == 0.0)
            return moins_rec(a->suivant, b->suivant);
        POINTEUR m  = nouveau_maillon(coeff, a->exposant);
        m->suivant  = moins_rec(a->suivant, b->suivant);
        return m;
    }
}
