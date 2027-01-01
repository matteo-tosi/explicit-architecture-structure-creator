namespace DotNetExtensions.Pagination
{
    public static class QueryablePaginationExtensions
    {
        private const short {{Code_DefaultPageSize}} = 20;
        /// <summary>
        /// {{Comment_Pagination}}
        /// </summary>
        public static IQueryable<T> AddPaginateQueryCondition<T>(this IQueryable<T> query, IPaginableQuery paginableQuery, int totalElements)
            where T : class
        {
            if (paginableQuery == null || paginableQuery.CurrentIndexPage == null || paginableQuery.MaxElementForPage == null)
            {
                return query;
            }
            // {{Comment_DefaultPageSize}}
            var {{Code_maximumElementsPerPage}} = paginableQuery.MaxElementForPage.Value == 0
                ? {{Code_DefaultPageSize}}
                : paginableQuery.MaxElementForPage.Value;
            var {{Code_lastPage}} = (totalElements + {{Code_maximumElementsPerPage}} - 1) / {{Code_maximumElementsPerPage}};
            var {{Code_pageToShow}} = Math.Min((int)paginableQuery.CurrentIndexPage.Value, {{Code_lastPage}});
            // {{Comment_FirstPage}}
            if ({{Code_pageToShow}} < 1)
            {
                {{Code_pageToShow}} = 1;
            }
            return query.Skip(({{Code_pageToShow}} - 1) * {{Code_maximumElementsPerPage}}).Take({{Code_maximumElementsPerPage}});
        }
    }
}
