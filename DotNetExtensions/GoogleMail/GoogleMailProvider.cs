using MailKit.Net.Smtp;
using MimeKit;

namespace DotNetExtensions.GoogleMail
{
    public sealed class GoogleMailProvider
    {
        private readonly string _smtpUser;
        private readonly string _smtpPassword;

        public GoogleMailProvider(string smtpUser, string smtpPassword)
        {
            _smtpUser = smtpUser;
            _smtpPassword = smtpPassword;
        }

        public async Task SendMessageAsync(GoogleMailParams gmailParams, CancellationToken cancellationToken = default)
        {
            var email = new MimeMessage();

            email.From.Add(new MailboxAddress(gmailParams.SenderName, gmailParams.SenderEmail));
            email.To.Add(new MailboxAddress(gmailParams.ReceiverName, gmailParams.ReceiverEmail));

            email.Subject = gmailParams.Subject;
            email.Body = new TextPart(MimeKit.Text.TextFormat.Html)
            {
                Text = gmailParams.Body
            };

            using (var smtp = new SmtpClient())
            {
                await smtp.ConnectAsync(host: "smtp.gmail.com", port: 587, useSsl: false, cancellationToken);

                // Note: only needed if the SMTP server requires authentication
                await smtp.AuthenticateAsync(_smtpUser, _smtpPassword, cancellationToken);

                //TODO: occorre loggare che cosa avviene in questo frangente
                _ = await smtp.SendAsync(email, cancellationToken);

                await smtp.DisconnectAsync(quit: true, cancellationToken);
            }
        }
    }
}
