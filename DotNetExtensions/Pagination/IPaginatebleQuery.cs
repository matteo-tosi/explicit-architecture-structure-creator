namespace DotNetExtensions.Pagination
{
    public interface IPaginatebleQuery
    {
        /// <summary>
        /// Numero pagina per la paginazione
        /// </summary>
        public short? CurrentIndexPage { get; init; }

        /// <summary>
        /// Limite massimo di elementi per la pagina
        /// </summary>
        public short? MaxElementForPage { get; init; }
    }
}
