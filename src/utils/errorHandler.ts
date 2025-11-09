/**
 * Gestionnaire d'erreurs pour l'application
 */

export interface ApiError {
  code?: string;
  message: string;
  details?: string;
}

export function getErrorMessage(error: any): string {
  if (!error) return 'Une erreur inattendue s\'est produite';

  // Erreur Supabase
  if (error.code) {
    switch (error.code) {
      case '42P01':
        return 'La table demandée n\'existe pas. Veuillez exécuter les migrations SQL dans Supabase Dashboard. Consultez GUIDE_MIGRATIONS_SUPABASE.md pour les instructions.';
      case '42501':
        return 'Permission refusée. Vérifiez les politiques RLS dans Supabase.';
      case '23505':
        return 'Cette transaction existe déjà (référence dupliquée).';
      case '23503':
        return 'Erreur de référence. L\'utilisateur ou la ressource n\'existe pas.';
      case '23514':
        return 'Violation de contrainte. Vérifiez les données saisies.';
      case 'PGRST116':
        return 'Aucun résultat trouvé.';
      default:
        return error.message || `Erreur ${error.code}: ${error.details || 'Erreur inconnue'}`;
    }
  }

  // Erreur avec message
  if (error.message) {
    // Vérifier les messages spécifiques
    if (error.message.includes('does not exist') || error.message.includes('schema cache')) {
      return 'La table n\'existe pas dans la base de données. Veuillez exécuter les migrations SQL dans Supabase Dashboard. Consultez GUIDE_MIGRATIONS_SUPABASE.md.';
    }
    if (error.message.includes('permission') || error.message.includes('policy') || error.message.includes('RLS')) {
      return 'Permission refusée. Les politiques RLS peuvent bloquer cette opération. Exécutez la migration 20250116000002_fix_transactions_rls_policies.sql.';
    }
    if (error.message.includes('row-level security')) {
      return 'Erreur de sécurité. Vérifiez les politiques RLS dans Supabase. Exécutez la migration 20250116000002_fix_transactions_rls_policies.sql.';
    }
    return error.message;
  }

  // Erreur avec error.error (nested)
  if (error.error) {
    return getErrorMessage(error.error);
  }

  // Erreur de type string
  if (typeof error === 'string') {
    return error;
  }

  return 'Une erreur inattendue s\'est produite. Veuillez réessayer.';
}

export function logError(error: any, context?: string) {
  const message = getErrorMessage(error);
  console.error(`[${context || 'Error'}]`, {
    message,
    error,
    code: error?.code,
    details: error?.details,
  });
  return message;
}

