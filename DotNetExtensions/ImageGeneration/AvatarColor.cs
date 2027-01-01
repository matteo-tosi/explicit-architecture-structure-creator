using System.Text.RegularExpressions;

namespace DotNetExtensions.ImageGeneration
{
    public sealed partial record AvatarColor
    {
        public string HexadecimalColorCode { get; init; }

        private static readonly Regex _hexColorRegex = HexadecimalColorCodeRegex();

        public AvatarColor(string hexadecimalColorCode)
        {
            this.HexadecimalColorCode = hexadecimalColorCode;

            this.EnsureValidState();
        }
        private void EnsureValidState()
        {
            if (string.IsNullOrWhiteSpace(this.HexadecimalColorCode))
            {
                throw new ArgumentNullException();
            }

            if (!_hexColorRegex.IsMatch(this.HexadecimalColorCode))
            {
                throw new FormatException(message: "Color format not valid.");
            }
        }

        [GeneratedRegex("^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$")]
        private static partial Regex HexadecimalColorCodeRegex();
    }
}
