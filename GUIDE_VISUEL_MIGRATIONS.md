# 📸 Guide Visuel - Exécuter les Migrations SQL

## 🎯 Objectif
Créer toutes les tables nécessaires dans Supabase pour que l'application fonctionne.

## 📋 Étapes Détaillées

### Étape 1 : Accéder à Supabase Dashboard

1. Ouvrez votre navigateur
2. Allez sur **https://supabase.com/dashboard**
3. Connectez-vous
4. Sélectionnez votre projet **MFALANGA**

### Étape 2 : Ouvrir SQL Editor

1. Dans le menu de gauche, cherchez **"SQL Editor"**
2. Cliquez sur **"SQL Editor"**
3. Vous verrez une interface avec un éditeur de code SQL

### Étape 3 : Créer une Nouvelle Query

1. Cliquez sur le bouton **"New query"** (en haut à gauche)
2. Ou utilisez le raccourci clavier (généralement indiqué)

### Étape 4 : Ouvrir le Fichier de Migration

1. Dans votre projet, ouvrez le fichier :
   ```
   supabase/migrations/ALL_MIGRATIONS_COMBINED.sql
   ```
2. **Sélectionnez tout le contenu** :
   - Appuyez sur **Ctrl+A** (Windows) ou **Cmd+A** (Mac)
3. **Copiez le contenu** :
   - Appuyez sur **Ctrl+C** (Windows) ou **Cmd+C** (Mac)

### Étape 5 : Coller dans SQL Editor

1. Retournez dans Supabase SQL Editor
2. **Collez le contenu** dans l'éditeur :
   - Appuyez sur **Ctrl+V** (Windows) ou **Cmd+V** (Mac)
3. Vous devriez voir tout le code SQL dans l'éditeur

### Étape 6 : Exécuter la Migration

1. **Vérifiez** que tout le code est bien collé
2. Cliquez sur le bouton **"Run"** (en bas à droite)
   - Ou appuyez sur **Ctrl+Enter** (Windows) ou **Cmd+Enter** (Mac)
3. **Attendez** que l'exécution se termine (10-30 secondes)
4. Vous devriez voir un message **"Success"** en vert

### Étape 7 : Vérifier le Résultat

Dans SQL Editor, exécutez cette requête de vérification :

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('transactions', 'users_profile', 'wallets', 'agents');
```

**Résultat attendu :** Vous devriez voir les 4 tables listées.

## ✅ Confirmation

Si tout s'est bien passé :

1. ✅ Vous voyez "Success" dans SQL Editor
2. ✅ La requête de vérification retourne les 4 tables
3. ✅ Pas d'erreurs dans les logs

## 🎉 Prochaine Étape

1. **Retournez dans votre application**
2. **Rafraîchissez la page** (F5)
3. **Essayez de recharger** votre portefeuille
4. **L'erreur devrait disparaître** ✅

## ❌ Si Vous Avez une Erreur

### Erreur : "relation already exists"
**C'est normal !** Cela signifie que certaines tables existent déjà.
**Solution :** Continuez, la migration utilise `IF NOT EXISTS` donc elle ignore les tables existantes.

### Erreur : "permission denied"
**Cause :** Vous n'avez pas les permissions d'administrateur.
**Solution :** Assurez-vous d'être connecté en tant qu'administrateur du projet.

### Erreur : "syntax error near..."
**Cause :** Le fichier n'a pas été copié correctement.
**Solution :** 
1. Vérifiez que vous avez copié TOUT le contenu du fichier
2. Essayez de copier à nouveau
3. Vérifiez qu'il n'y a pas d'erreurs de copier-coller

### Erreur : "extension already exists"
**C'est normal !** Les extensions UUID et pgcrypto existent peut-être déjà.
**Solution :** Continuez, la migration utilise `IF NOT EXISTS`.

## 📝 Résumé Rapide

```
1. Ouvrir Supabase Dashboard
2. Aller dans SQL Editor
3. Créer une nouvelle query
4. Ouvrir ALL_MIGRATIONS_COMBINED.sql
5. Copier tout le contenu (Ctrl+A, Ctrl+C)
6. Coller dans SQL Editor (Ctrl+V)
7. Exécuter (Run ou Ctrl+Enter)
8. Attendre le message "Success"
9. Rafraîchir l'application
10. Tester le rechargement
```

## 🆘 Besoin d'Aide ?

Si vous rencontrez toujours des problèmes :

1. **Vérifiez les logs** dans Supabase Dashboard → Logs
2. **Vérifiez la console** du navigateur (F12)
3. **Consultez** `GUIDE_MIGRATIONS_SUPABASE.md` pour plus de détails
4. **Vérifiez** que vous êtes bien administrateur du projet Supabase

## ✅ Checklist Finale

- [ ] Supabase Dashboard ouvert
- [ ] SQL Editor ouvert
- [ ] Nouvelle query créée
- [ ] Fichier ALL_MIGRATIONS_COMBINED.sql ouvert
- [ ] Tout le contenu copié
- [ ] Contenu collé dans SQL Editor
- [ ] Migration exécutée
- [ ] Message "Success" visible
- [ ] Vérification des tables réussie
- [ ] Application rafraîchie
- [ ] Test de rechargement réussi

Une fois toutes les cases cochées, tout devrait fonctionner ! 🎉

