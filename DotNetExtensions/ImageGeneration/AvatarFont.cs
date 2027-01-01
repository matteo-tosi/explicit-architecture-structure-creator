namespace DotNetExtensions.ImageGeneration
{
    public sealed class AvatarFont
    {
        public short SizeInPixel { get; init; }
        public string FontPath { get; init; }

        public AvatarFont(short sizeInPixel, string fontPath)
        {
            this.SizeInPixel = sizeInPixel;
            this.FontPath = fontPath;

            this.EnsureValidState();
        }

        private void EnsureValidState()
        {
            if (this.SizeInPixel <= 0)
            {
                throw new ArgumentOutOfRangeException();
            }

            if (string.IsNullOrWhiteSpace(this.FontPath))
            {
                throw new ArgumentNullException();
            }
        }
    }
}
