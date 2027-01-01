namespace DotNetExtensions.LinqExtensions
{
    public static class LinqExtensions
    {
        /// <summary>
        /// {{Comment_DictionaryGroupBy}}
        /// </summary>
        public static Dictionary<TKey, List<TValue>> DictionaryGroupBy<TKey, TValue>(
            this IEnumerable<TValue> source,
            Func<TValue, TKey> keySelector)
            where TKey : notnull
        {
            return source
                .GroupBy(keySelector)
                .ToDictionary({{Code_group}} => {{Code_group}}.Key, {{Code_group}} => {{Code_group}}.ToList());
        }

        /// <summary>
        /// {{Comment_DictionaryGroupByProjection}}
        /// </summary>
        public static Dictionary<TKey, TElement> DictionaryGroupBy<TKey, TValue, TElement>(
            this IEnumerable<TValue> source,
            Func<TValue, TKey> keySelector,
            Func<IEnumerable<TValue>, TElement> elementSelector)
            where TKey : notnull
        {
            return source
                .GroupBy(keySelector)
                .ToDictionary({{Code_group}} => {{Code_group}}.Key, {{Code_group}} => elementSelector({{Code_group}}));
        }
    }
}
