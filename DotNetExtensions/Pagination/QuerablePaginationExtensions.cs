namespace DotNetExtensions.Pagination
{
    public static class QuerablePaginationExtensions
    {
        /// <summary>
        /// Costante per il numero limite di elementi nella pagina
        /// </summary>
        private const short LIMIT_DEFAULT_VALUE = 20;

        /// <summary>
        /// Effettua la paginazione della query, controllando il numero di elementi, in modo da gestire la pagina visualizzata in caso di applicazione di filtri.
        /// </summary>
        public static IQueryable<T> AddPaginateQueryCondition<T>(this IQueryable<T> query, IPaginatebleQuery paginatebleQuery, int totalElements) where T : class
        {
            if (paginatebleQuery == null
                || paginatebleQuery.CurrentIndexPage == null
                || paginatebleQuery.MaxElementForPage == null)
            {
                return query;
            }

            // Se la pagina corrente non è la prima, occorre controllare quale è la pagina in base al numero di
            // elementi caricati
            int pageToShow = paginatebleQuery.CurrentIndexPage.Value;
            if (paginatebleQuery.CurrentIndexPage.Value > 0)
            {
                // Prende solo la parte intera, volutamente, della divisione (che dovrà essere sommata al resto)
                var lastPage = totalElements / paginatebleQuery.MaxElementForPage.Value;

                // Se la divisione ha resto, va aggiunta una pagina
                if ((totalElements % paginatebleQuery.MaxElementForPage.Value) > 0)
                {
                    lastPage++;
                }

                // Nel caso l'ultima pagina sia precedente a quella attuale, va cambiata la visualizzazione
                if (lastPage > pageToShow)
                {
                    pageToShow = lastPage;
                }
            }

            // Se risultano 0 pagine da visualizzare, impostiamo comunque ad 1 la pagina, in modo da poter eseguire la query lo stesso
            if (pageToShow == 0)
            {
                pageToShow = 1;
            }

            // Se risultano 0 elementi da visualizzare, impostiamo comunque il limite al numero di default, in modo da poter eseguire la query lo stesso
            short maxElementForPage = paginatebleQuery.MaxElementForPage.Value;
            if (paginatebleQuery.MaxElementForPage == 0)
            {
                maxElementForPage = LIMIT_DEFAULT_VALUE;
            }

            // Applica la paginazione ed esce
            return query
                .Skip((pageToShow - 1) * maxElementForPage)
                .Take(maxElementForPage);
        }
    }
}
