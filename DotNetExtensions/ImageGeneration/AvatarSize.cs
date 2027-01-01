namespace DotNetExtensions.ImageGeneration
{
    public sealed record AvatarSize
    {
        public short HeightInPixel { get; init; }
        public short WidthInPixel { get; init; }

        public AvatarSize(short heightInPixel, short widthInPixel)
        {
            this.HeightInPixel = heightInPixel;
            this.WidthInPixel = widthInPixel;

            this.EnsureValidState();
        }

        private void EnsureValidState()
        {
            if (this.HeightInPixel <= 0)
            {
                throw new ArgumentOutOfRangeException();
            }

            if (this.WidthInPixel <= 0)
            {
                throw new ArgumentOutOfRangeException();
            }
        }
    }
}
