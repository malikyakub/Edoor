import '../services/supabase_service.dart';
import 'logger.dart';

class DbSchemaHelper {
  /// Check if a column exists in the profiles table
  static Future<bool> checkColumnExists(String columnName) async {
    try {
      // Try to select the column - if it doesn't exist, it will throw an error
      await SupabaseService.client
          .from('profiles')
          .select(columnName)
          .limit(1);
      Logger.info('Column "$columnName" exists in profiles table', tag: 'DbSchemaHelper');
      return true;
    } catch (e) {
      Logger.warning('Column "$columnName" does not exist in profiles table', tag: 'DbSchemaHelper', error: e);
      return false;
    }
  }

  /// Get all columns from the profiles table by trying to fetch a row
  static Future<List<String>?> getProfileColumns() async {
    try {
      final response = await SupabaseService.client
          .from('profiles')
          .select('*')
          .limit(1)
          .maybeSingle();
      
      if (response != null) {
        final columns = (response as Map<String, dynamic>).keys.toList();
        Logger.info('Found columns in profiles table: $columns', tag: 'DbSchemaHelper');
        return columns;
      } else {
        // Table is empty, try to get schema from information_schema
        Logger.info('Profiles table is empty, cannot infer columns', tag: 'DbSchemaHelper');
        return null;
      }
    } catch (e, stackTrace) {
      Logger.error('Error getting profile columns', tag: 'DbSchemaHelper', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// Diagnose schema issues by checking common column names
  static Future<Map<String, dynamic>> diagnoseSchema() async {
    Logger.info('Diagnosing profiles table schema...', tag: 'DbSchemaHelper');
    final diagnosis = <String, dynamic>{
      'batch_exists': false,
      'year_exists': false,
      'columns': <String>[],
    };

    // Check for batch column
    diagnosis['batch_exists'] = await checkColumnExists('batch');
    
    // Check for year column
    diagnosis['year_exists'] = await checkColumnExists('year');
    
    // Get all columns
    final columns = await getProfileColumns();
    if (columns != null) {
      diagnosis['columns'] = columns;
    }

    Logger.info('Schema diagnosis: $diagnosis', tag: 'DbSchemaHelper');
    return diagnosis;
  }
}

