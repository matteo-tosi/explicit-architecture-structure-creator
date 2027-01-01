namespace DotNetExtensions.LinqExtensions
{
    public static class LinqExtensions
    {
        /// <summary>
        /// Raggruppa la raccolta di elementi utilizzando come chiave i valori 
        /// ritornati dal <paramref name="keySelector"/>, e li ritorna in un dizionario.
        /// </summary>
        public static Dictionary<TKey, List<TValue>> DictionaryGroupBy<TKey, TValue>(
            this IEnumerable<TValue> source, Func<TValue, TKey> keySelector)
            where TKey : notnull
        {
            return source
                .GroupBy(keySelector)
                .ToDictionary(g => g.Key, g => g.ToList());
        }

        /// <summary>
        /// Raggruppa la raccolta di elementi utilizzando come chiave i valori 
        /// ritornati dal <paramref name="keySelector"/>, e li ritorna in un dizionario,
        /// selezionando ogni elemento con il selettore <paramref name="elementSelector"/>.
        /// </summary>
        public static Dictionary<TKey, TElement> DictionaryGroupBy<TKey, TValue, TElement>(
            this IEnumerable<TValue> source, Func<TValue, TKey> keySelector,
            Func<IEnumerable<TValue>, TElement> elementSelector)
            where TKey : notnull
        {
            return source
                .GroupBy(keySelector)
                .ToDictionary(g => g.Key, g => elementSelector(g));
        }
    }
}
