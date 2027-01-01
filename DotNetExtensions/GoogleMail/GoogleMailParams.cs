namespace DotNetExtensions.GoogleMail
{
    public sealed class GoogleMailParams
    {
        public string SenderName { get; init; }
        public string SenderEmail { get; init; }
        public string? ReceiverName { get; init; }
        public string ReceiverEmail { get; init; }
        public string Subject { get; init; }
        public string Body { get; init; }

        public GoogleMailParams(string senderName, string senderEmail, string? receiverName, string receiverEmail, string subject, string body)
        {
            this.SenderName = senderName;
            this.SenderEmail = senderEmail;
            this.ReceiverName = receiverName;
            this.ReceiverEmail = receiverEmail;
            this.Subject = subject;
            this.Body = body;
        }
    }
}
