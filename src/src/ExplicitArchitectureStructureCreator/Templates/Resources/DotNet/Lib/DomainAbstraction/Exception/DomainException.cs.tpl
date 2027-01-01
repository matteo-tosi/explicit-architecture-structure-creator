namespace DotNetExtensions.DomainAbstraction.Exception
{
    /// <summary>
    /// {{Comment_DomainException}}
    /// </summary>
    public class DomainException : System.Exception
    {
        public DomainException(string message)
            : base(message)
        { }
    }
}
