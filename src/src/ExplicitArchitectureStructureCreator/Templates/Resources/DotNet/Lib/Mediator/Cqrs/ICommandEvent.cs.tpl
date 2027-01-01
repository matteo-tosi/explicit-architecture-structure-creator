using MediatR;

namespace DotNetExtensions.Mediator.Cqrs
{
    /// <summary>
    /// {{Comment_Command}}
    /// </summary>
    public interface ICommandEvent<out TResponse> : IRequest<TResponse>
    { }
}
