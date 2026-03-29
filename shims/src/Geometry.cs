namespace Aveva.Core.Geometry
{
    public class Direction
    {
        public static Direction Create(double x, double y, double z)
        {
            return new Direction();
        }
    }

    public class Position
    {
        public double X { get; set; }

        public double Y { get; set; }

        public double Z { get; set; }

        public static Position Create(double x, double y, double z)
        {
            return new Position
            {
                X = x,
                Y = y,
                Z = z,
            };
        }
    }

    public class Orientation
    {
        public static Orientation Create(Direction xAxis, Direction yAxis)
        {
            return new Orientation();
        }
    }

    public class LimitsBox
    {
        public static LimitsBox Create(Position first, Position second)
        {
            return new LimitsBox();
        }
    }
}