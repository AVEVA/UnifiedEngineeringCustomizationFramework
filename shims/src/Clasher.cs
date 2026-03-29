using System;
using Aveva.Core.Database;
using Aveva.Core.Geometry;

namespace Aveva.Core3D.Clasher
{
    public enum SpatialMapStatus
    {
        Unknown,
        Complete,
    }

    public class SpatialMap
    {
        public static SpatialMap Instance { get; } = new SpatialMap();

        public SpatialMapStatus CheckSpatialMap(Db db)
        {
            return SpatialMapStatus.Complete;
        }

        public void BuildSpatialMap()
        {
        }
    }

    public class ClashOptions
    {
        public bool IncludeTouches { get; set; }

        public double Clearance { get; set; }

        public static ClashOptions Create()
        {
            return new ClashOptions();
        }
    }

    public class ObstructionList
    {
        public static ObstructionList Create()
        {
            return new ObstructionList();
        }
    }

    public class ClashSet
    {
        public Clash[] Clashes { get; set; } = Array.Empty<Clash>();

        public static ClashSet Create()
        {
            return new ClashSet();
        }
    }

    public class Clasher
    {
        public static Clasher Instance { get; } = new Clasher();

        public bool CheckAll(ClashOptions options, ObstructionList obstructions, ClashSet clashSet)
        {
            return false;
        }
    }

    public class Clash
    {
        public DbElement First { get; set; } = new DbElement();

        public DbElement Second { get; set; } = new DbElement();

        public ClashType Type { get; set; }

        public Position ClashPosition { get; set; } = Position.Create(0d, 0d, 0d);
    }

    public enum ClashType
    {
        None,
    }
}