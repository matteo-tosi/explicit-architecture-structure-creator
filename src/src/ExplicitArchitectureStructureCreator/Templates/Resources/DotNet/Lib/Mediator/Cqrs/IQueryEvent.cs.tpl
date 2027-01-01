using MediatR;

namespace DotNetExtensions.Mediator.Cqrs
{
    /// <summary>
    /// {{Comment_Query}}
    /// </summary>
    public interface IQueryEvent<out TResponse> : IRequest<TResponse>
    { }
}
