namespace DotNetExtensions.Pagination
{
    /// <summary>
    /// {{Comment_PaginableQuery}}
    /// </summary>
    public interface IPaginableQuery
    {
        /// <summary>
        /// {{Comment_CurrentIndexPage}}
        /// </summary>
        short? CurrentIndexPage { get; init; }

        /// <summary>
        /// {{Comment_MaxElementForPage}}
        /// </summary>
        short? MaxElementForPage { get; init; }
    }
}
