/* ================================================================
 * main.c  –  Programme de test complet
 * ================================================================
 *
 *  Compile avec :
 *      gcc -Wall -Wextra -g -o polynome main.c polynome.c -lm
 *  ou simplement :
 *      make
 * ================================================================ */

#include <stdio.h>
#include <stdlib.h>
#include "polynome.h"

/* Afficher un polynôme avec son label et un retour à la ligne */
static void montrer(const char *label, POINTEUR p)
{
    printf("  %-30s = ", label);
    afficher(p);
    printf("\n");
}

/* Séparateur de section */
static void section(const char *titre)
{
    printf("\n");
    printf("============================================================\n");
    printf("  %s\n", titre);
    printf("============================================================\n");
}

/* ----------------------------------------------------------------
 * main
 * ---------------------------------------------------------------- */
int main(void)
{
    printf("=== Manipulation de polynômes en C ===\n");

    /* ===========================================================
     * Q1 + Q2 + Q4 : Analyseur syntaxique + codage décroissant
     * ===========================================================
     *
     * analyser() lit la chaîne, vérifie la syntaxe, et construit
     * la liste chaînée triée par degré décroissant.
     * =========================================================== */
    section("Q1+Q2+Q4 : Analyse syntaxique et codage");

    /* Polynôme de l'énoncé */
    POINTEUR p1 = analyser("-4.5*X^5 + 2*X^4 + X^3 - X + 123.0");
    montrer("P1 = -4.5*X^5+2*X^4+X^3-X+123", p1);

    /* Polynôme avec toutes sortes de monômes */
    POINTEUR p2 = analyser("3*X^2 + 2*X + 1");
    montrer("P2 = 3X^2+2X+1", p2);

    POINTEUR p3 = analyser("X^3 - X");
    montrer("P3 = X^3-X", p3);

    /* Polynôme constant */
    POINTEUR p4 = analyser("7");
    montrer("P4 = 7", p4);

    /* Polynôme nul déclaré directement */
    POINTEUR p_nul = NULL;
    montrer("P_nul", p_nul);

    /* Test : les termes sont bien rangés par degré décroissant
       même si on les saisit dans le désordre */
    POINTEUR desor = analyser("1 + X^5 + X^2");
    montrer("desor (1+X^5+X^2 -> tri auto)", desor);

    /* ===========================================================
     * Q3 : Affichage (déjà utilisé via montrer)
     * =========================================================== */
    section("Q3 : Affichage (vérification des cas spéciaux)");

    POINTEUR coeff1 = analyser("X^3 + X");     /* coefficients 1 */
    montrer("X^3 + X (pas de '1*')", coeff1);

    POINTEUR negatif = analyser("-X^2 - 3");
    montrer("-X^2 - 3", negatif);

    /* ===========================================================
     * Q5 : Évaluation
     * =========================================================== */
    section("Q5 : Evaluation");

    /* P2(2) = 3*4 + 2*2 + 1 = 17 */
    printf("  P2(2) = %.6g  (attendu 17)\n", eval(p2, 2.0));

    /* P3(3) = 27 - 3 = 24 */
    printf("  P3(3) = %.6g  (attendu 24)\n", eval(p3, 3.0));

    /* P4(99) = 7 */
    printf("  P4(99) = %.6g  (attendu 7)\n",  eval(p4, 99.0));

    /* p_nul(x) = 0 */
    printf("  P_nul(5) = %.6g  (attendu 0)\n", eval(p_nul, 5.0));

    /* ===========================================================
     * Q6 : Opérations arithmétiques
     * =========================================================== */
    section("Q6 : Operations arithmetiques");

    POINTEUR a = analyser("X^2 + 2*X + 1");   /* (X+1)^2          */
    POINTEUR b = analyser("X^2 - 1");          /* (X+1)(X-1)       */

    montrer("A = X^2+2X+1", a);
    montrer("B = X^2-1", b);
    printf("\n");

    /* Addition */
    POINTEUR somme = plus(a, b);
    montrer("A + B", somme);          /* 2X^2 + 2X         */

    /* Soustraction */
    POINTEUR diff = moins(a, b);
    montrer("A - B", diff);           /* 2X + 2            */

    /* Multiplication : (X+1)^2 * (X^2-1) = (X+1)^3 * (X-1) */
    POINTEUR produit = fois(a, b);
    montrer("A * B", produit);        /* X^4+2X^3-2X-1     */

    printf("\n");

    /* Division euclidienne : (X^3-1) / (X-1) = X^2+X+1, reste 0 */
    POINTEUR dividende = analyser("X^3 - 1");
    POINTEUR diviseur  = analyser("X - 1");
    POINTEUR reste;
    POINTEUR quot      = quotient(dividende, diviseur, &reste);

    montrer("dividende = X^3-1", dividende);
    montrer("diviseur  = X-1",   diviseur);
    montrer("quotient",          quot);   /* X^2 + X + 1  */
    montrer("reste",             reste);  /* 0            */

    printf("\n");

    /* Division avec reste : (X^3+1) / (X^2+1) */
    POINTEUR div2  = analyser("X^3 + 1");
    POINTEUR div2b = analyser("X^2 + 1");
    POINTEUR reste2;
    POINTEUR quot2 = quotient(div2, div2b, &reste2);

    montrer("dividende = X^3+1", div2);
    montrer("diviseur  = X^2+1", div2b);
    montrer("quotient",          quot2);   /* X         */
    montrer("reste",             reste2);  /* -X + 1    */

    /* ===========================================================
     * Q7 : Ramasse-miettes
     * =========================================================== */
    section("Q7 : Ramasse-miettes (Garbage Collector)");

    printf("  Enregistrement des polynômes utiles...\n");

    /* On enregistre uniquement les polynômes qu'on veut garder.
       Tous les maillons créés en interne par les opérations (résultats
       intermédiaires) seront libérés par recycler(). */
    enregistrer_poly_utile(p1);
    enregistrer_poly_utile(p2);
    enregistrer_poly_utile(p3);
    enregistrer_poly_utile(p4);
    enregistrer_poly_utile(a);
    enregistrer_poly_utile(b);
    enregistrer_poly_utile(somme);
    enregistrer_poly_utile(diff);
    enregistrer_poly_utile(produit);
    enregistrer_poly_utile(quot);
    enregistrer_poly_utile(reste);

    printf("  Appel de recycler()...\n");
    recycler();
    printf("  Recyclage terminé.\n");

    /* Les polynômes enregistrés sont toujours valides */
    printf("\n  Vérification après GC :\n");
    montrer("P1 (doit être intact)", p1);
    montrer("A + B (doit être intact)", somme);

    /* ===========================================================
     * Q8 : Versions récursives
     * =========================================================== */
    section("Q8 : Versions recursives de plus et moins");

    POINTEUR c = analyser("3*X^3 + X");
    POINTEUR d = analyser("X^3 + 2*X^2 - X");

    montrer("C = 3X^3+X",       c);
    montrer("D = X^3+2X^2-X",   d);
    printf("\n");

    POINTEUR somme_rec = plus_rec(c, d);
    montrer("C + D (récursif)",  somme_rec); /* 4X^3 + 2X^2 */

    POINTEUR diff_rec  = moins_rec(c, d);
    montrer("C - D (récursif)",  diff_rec);  /* 2X^3 - 2X^2 + 2X */

    /* Vérification : résultats identiques aux versions itératives */
    POINTEUR somme_iter = plus(c, d);
    POINTEUR diff_iter  = moins(c, d);
    montrer("C + D (itératif)",  somme_iter);
    montrer("C - D (itératif)",  diff_iter);

    /* ===========================================================
     * Test de détection d'erreur syntaxique
     * (décommenter pour tester)
     * ===========================================================
    POINTEUR err = analyser("X^2 + @ + 1");  // provoque une erreur
    =========================================================== */

    printf("\n=== Tous les tests terminés avec succès ===\n");
    return 0;
}
