using Aveva.Core.Database;

namespace Aveva.Core.Database.Filters
{
    public class TypeFilter
    {
        public TypeFilter()
        {
        }

        public TypeFilter(DbElementType type)
        {
        }

        public void Add(DbElementType type)
        {
        }

        public DbElement FirstMember(DbElement element)
        {
            return new DbElement();
        }

        public DbElement Next(DbElement element)
        {
            return new DbElement();
        }

        public DbElement[] Members(DbElement element)
        {
            return System.Array.Empty<DbElement>();
        }

        public DbElement Parent(DbElement element)
        {
            return new DbElement();
        }
    }

    public class CompoundFilter
    {
        public void AddShow(object filter)
        {
        }
    }

    public class AndFilter : CompoundFilter
    {
        public void Add(object filter)
        {
        }

        public bool Valid(DbElement element)
        {
            return true;
        }
    }

    public class TrueFilter
    {
    }

    public class AttributeTrueFilter
    {
        public AttributeTrueFilter(DbAttribute attribute)
        {
        }

        public bool Valid(DbElement element)
        {
            return true;
        }
    }

    public class BelowOrAtType
    {
        public BelowOrAtType(DbElementType type)
        {
        }

        public bool ScanBelow(DbElement element)
        {
            return true;
        }
    }
}