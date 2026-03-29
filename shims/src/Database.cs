using System;
using System.Collections;
using System.Collections.Generic;
using Aveva.Core.Geometry;
using Aveva.Core.Utilities.Messaging;

namespace Aveva.Core.Database
{
    public class DbAttribute
    {
        public DbAttribute()
        {
        }

        public DbAttribute(string name)
        {
            Name = name;
        }

        public string Name { get; set; }

        public static DbAttribute GetDbAttribute(string name)
        {
            return new DbAttribute(name);
        }
    }

    public static class DbAttributeInstance
    {
        public static readonly DbAttribute NAME = new DbAttribute(nameof(NAME));
        public static readonly DbAttribute DESC = new DbAttribute(nameof(DESC));
        public static readonly DbAttribute BUIL = new DbAttribute(nameof(BUIL));
        public static readonly DbAttribute REV = new DbAttribute(nameof(REV));
        public static readonly DbAttribute PRES = new DbAttribute(nameof(PRES));
        public static readonly DbAttribute HREF = new DbAttribute(nameof(HREF));
        public static readonly DbAttribute LNTP = new DbAttribute(nameof(LNTP));
        public static readonly DbAttribute HDIR = new DbAttribute(nameof(HDIR));
        public static readonly DbAttribute POS = new DbAttribute(nameof(POS));
        public static readonly DbAttribute ORI = new DbAttribute(nameof(ORI));
        public static readonly DbAttribute FLNN = new DbAttribute(nameof(FLNN));
        public static readonly DbAttribute FLNM = new DbAttribute(nameof(FLNM));
        public static readonly DbAttribute AREA = new DbAttribute(nameof(AREA));
        public static readonly DbAttribute CREF = new DbAttribute(nameof(CREF));
        public static readonly DbAttribute ISNAME = new DbAttribute(nameof(ISNAME));
        public static readonly DbAttribute MEMB = new DbAttribute(nameof(MEMB));
        public static readonly DbAttribute DIAM = new DbAttribute(nameof(DIAM));
        public static readonly DbAttribute LCLM = new DbAttribute(nameof(LCLM));
        public static readonly DbAttribute LCLMH = new DbAttribute(nameof(LCLMH));
        public static readonly DbAttribute XLEN = new DbAttribute(nameof(XLEN));
        public static readonly DbAttribute YLEN = new DbAttribute(nameof(YLEN));
        public static readonly DbAttribute ZLEN = new DbAttribute(nameof(ZLEN));
    }

    public class DbElementType
    {
        public DbElementType()
        {
        }

        public DbElementType(string name)
        {
            Name = name;
        }

        public string Name { get; set; }

        public static DbElementType GetElementType(int hash)
        {
            return new DbElementType(hash.ToString());
        }

        public static DbElementType GetElementType(string name)
        {
            return new DbElementType(name);
        }

        public DbAttribute[] SystemAttributes()
        {
            return Array.Empty<DbAttribute>();
        }
    }

    public static class DbElementTypeInstance
    {
        public static readonly DbElementType SITE = new DbElementType(nameof(SITE));
        public static readonly DbElementType ZONE = new DbElementType(nameof(ZONE));
        public static readonly DbElementType EQUIPMENT = new DbElementType(nameof(EQUIPMENT));
        public static readonly DbElementType CYLINDER = new DbElementType(nameof(CYLINDER));
        public static readonly DbElementType BOX = new DbElementType(nameof(BOX));
        public static readonly DbElementType NOZZLE = new DbElementType(nameof(NOZZLE));
        public static readonly DbElementType PIPE = new DbElementType(nameof(PIPE));
        public static readonly DbElementType BRANCH = new DbElementType(nameof(BRANCH));
        public static readonly DbElementType GASKET = new DbElementType(nameof(GASKET));
        public static readonly DbElementType ELBOW = new DbElementType(nameof(ELBOW));
        public static readonly DbElementType TEE = new DbElementType(nameof(TEE));
    }

    public class DbElement
    {
        public static DbElement GetElement(string name)
        {
            return new DbElement
            {
                Name = name,
                IsValid = true,
            };
        }

        public string Name { get; set; }

        public bool IsValid { get; set; } = true;

        public DbElement Previous { get; set; } = new DbElement(false);

        public DbElement()
        {
        }

        private DbElement(bool valid)
        {
            IsValid = valid;
        }

        public void Delete()
        {
        }

        public DbElement Create(int position, DbElementType elementType)
        {
            return new DbElement();
        }

        public DbElement CreateAfter(DbElementType elementType)
        {
            return new DbElement();
        }

        public DbElement CreateFirst(DbElementType elementType)
        {
            return new DbElement();
        }

        public DbElement CreateLast(DbElementType elementType)
        {
            return new DbElement();
        }

        public void SetAttribute(DbAttribute attribute, object value)
        {
        }

        public string GetString(DbAttribute attribute)
        {
            return string.Empty;
        }

        public bool GetBool(DbAttribute attribute)
        {
            return false;
        }

        public int GetInteger(DbAttribute attribute)
        {
            return 0;
        }

        public double GetDouble(DbAttribute attribute)
        {
            return 0d;
        }

        public DbElement GetElement(DbAttribute attribute)
        {
            return new DbElement();
        }

        public Direction GetDirection(DbAttribute attribute)
        {
            return new Direction();
        }

        public Position GetPosition(DbAttribute attribute)
        {
            return Position.Create(0d, 0d, 0d);
        }

        public Orientation GetOrientation(DbAttribute attribute)
        {
            return new Orientation();
        }

        public string GetAsString(DbAttribute attribute)
        {
            return string.Empty;
        }

        public DbAttribute[] GetAttributes()
        {
            return Array.Empty<DbAttribute>();
        }

        public void Copy(DbElement element)
        {
        }

        public void CopyHierarchy(DbElement element, DbCopyOption options)
        {
        }

        public DbElement FirstMember()
        {
            return new DbElement();
        }

        public DbElement FirstMember(DbElementType type)
        {
            return new DbElement();
        }

        public void InsertAfterLast(DbElement element)
        {
        }

        public void InsertAfter(DbElement element)
        {
        }

        public DbElement Next()
        {
            return new DbElement();
        }

        public DbElement Next(DbElementType type)
        {
            return new DbElement();
        }

        public DbElement[] Members()
        {
            return Array.Empty<DbElement>();
        }

        public DbElement[] Members(DbElementType type)
        {
            return Array.Empty<DbElement>();
        }

        public DbElement Member(int index)
        {
            return new DbElement();
        }

        public DbElement[] GetElementArray(DbAttribute attribute, DbElementType type)
        {
            return Array.Empty<DbElement>();
        }

        public double EvaluateDouble(DbExpression expression, DbAttributeUnit unit)
        {
            return 0d;
        }

        public void SetRule(DbAttribute attribute, DbRule rule)
        {
        }

        public DbRule GetRule(DbAttribute attribute)
        {
            return new DbRule();
        }

        public void DeleteRule(DbAttribute attribute)
        {
        }

        public bool ExistRule(DbAttribute attribute)
        {
            return false;
        }

        public bool VerifyRule(DbAttribute attribute)
        {
            return false;
        }

        public void ExecuteRule(DbAttribute attribute)
        {
        }

        public void ExecuteAllRules()
        {
        }

        public void PropagateRules(DbAttribute attribute)
        {
        }

        public void Claim()
        {
        }

        public void Release()
        {
        }

        public void ClaimHierarchy()
        {
        }

        public void ReleaseHierarchy()
        {
        }

        public DbElementType GetElementType()
        {
            return new DbElementType();
        }

        public void ChangeType(DbElementType type)
        {
        }

        public bool AtDefault(DbAttribute attribute)
        {
            return true;
        }

        public bool IsDescendant(DbElement element)
        {
            return false;
        }

        public void SetAttributeDefault(DbAttribute attribute)
        {
        }
    }

    public class DBElementCollection : IEnumerable<DbElement>
    {
        public DBElementCollection(DbElement root)
        {
        }

        public DBElementCollection(DbElement root, object filter)
        {
        }

        public bool IncludeRoot { get; set; }

        public object Filter { get; set; }

        public DBElementEnumerator GetEnumerator()
        {
            return new DBElementEnumerator();
        }

        IEnumerator<DbElement> IEnumerable<DbElement>.GetEnumerator()
        {
            return GetEnumerator();
        }

        IEnumerator IEnumerable.GetEnumerator()
        {
            return GetEnumerator();
        }
    }

    public class DBElementEnumerator : IEnumerator<DbElement>
    {
        public DbElement Current => new DbElement();

        object IEnumerator.Current => Current;

        public bool MoveNext()
        {
            return false;
        }

        public void Reset()
        {
        }

        public void Dispose()
        {
        }
    }

    public class DbCopyOption
    {
        public string FromName { get; set; }

        public string ToName { get; set; }

        public bool Rename { get; set; }
    }

    public class DbExpression
    {
        public static DbExpression Parse(string expression)
        {
            return new DbExpression();
        }
    }

    public enum DbAttributeUnit
    {
        DIST,
    }

    public enum DbRuleStatus
    {
        DYNAMIC,
    }

    public enum DbExpressionType
    {
        REAL,
    }

    public class DbRule
    {
        public static DbRule CreateDbRule(DbExpression expression, DbRuleStatus status, DbExpressionType expressionType)
        {
            return new DbRule();
        }
    }

    public class Project
    {
        public static Project CurrentProject { get; } = new Project();

        public string Name { get; set; } = string.Empty;

        public string UserName { get; set; } = string.Empty;

        public bool IsOpen()
        {
            return false;
        }

        public void Open(string project, string username, string password)
        {
            Name = project;
            UserName = username;
        }

        public void Close()
        {
        }
    }

    public class MDB
    {
        public static MDB CurrentMDB { get; } = new MDB();

        public string Name { get; set; } = string.Empty;

        public void SaveWork(string description)
        {
        }

        public void CloseMDB()
        {
        }

        public void Open(MDBSetup setup, out PdmsMessage error)
        {
            error = new PdmsMessage();
        }

        public Db[] GetDBArray(DbType type)
        {
            return Array.Empty<Db>();
        }

        public DbElement GetFirstWorld(DbType type)
        {
            return new DbElement();
        }

        public void QuitWork()
        {
        }
    }

    public class MDBSetup
    {
        public static MDBSetup CreateMDBSetup(string name, out PdmsMessage error)
        {
            error = new PdmsMessage();
            return new MDBSetup();
        }
    }

    public class Db
    {
        public string Name { get; set; } = string.Empty;
    }

    public enum DbType
    {
        Design,
    }

    public class NameTable : IEnumerable<DbElement>
    {
        public static NameTable GetNameTable(Db db, DbAttribute attribute, string prefix, string suffix)
        {
            return new NameTable();
        }

        public IEnumerator<DbElement> GetEnumerator()
        {
            return ((IEnumerable<DbElement>)Array.Empty<DbElement>()).GetEnumerator();
        }

        IEnumerator IEnumerable.GetEnumerator()
        {
            return GetEnumerator();
        }
    }

    public class ElementTreeNavigator
    {
        public ElementTreeNavigator(DbElement root, object filter)
        {
        }

        public DbElement FirstMemberInScan(DbElement element)
        {
            return new DbElement();
        }

        public DbElement NextInScan(DbElement element)
        {
            return new DbElement();
        }

        public DbElement Parent(DbElement element)
        {
            return new DbElement();
        }

        public DbElement[] MembersInScan(DbElement element)
        {
            return Array.Empty<DbElement>();
        }
    }

    public class DbQualifier
    {
    }

    public static class DbPseudoAttribute
    {
        public delegate double GetDoubleDelegate(DbElement element, DbAttribute attribute, DbQualifier qualifier);

        public static void AddGetDoubleAttribute(DbAttribute attribute, DbElementType type, GetDoubleDelegate callback)
        {
        }
    }

    public static class DbPostElementChange
    {
        public delegate void PostCreateDelegate(DbElement element);

        public delegate void PreDeleteDelegate(DbElement element);

        public delegate void PostMoveDelegate(DbElement element, DbElement oldOwner, int oldPosition);

        public delegate void PostAttributeChangeDelegate(DbElement element, DbAttribute attribute);

        public delegate void PostRefAttributeChangeDelegate(DbElement element, DbAttribute attribute, DbElement oldReference);

        public static void AddPostCreateElement(DbElementType type, PostCreateDelegate callback)
        {
        }

        public static void AddPreDeleteElement(DbElementType type, PreDeleteDelegate callback)
        {
        }

        public static void AddPostMoveElement(DbElementType type, PostMoveDelegate callback)
        {
        }

        public static void AddPostAttributeChange(DbAttribute attribute, PostAttributeChangeDelegate callback)
        {
        }

        public static void AddPostRefAttributeChange(DbAttribute attribute, PostRefAttributeChangeDelegate callback)
        {
        }
    }

    public class Spatial
    {
        public static Spatial Instance { get; } = new Spatial();

        public DbElement[] ElementsInBox(LimitsBox limitsBox, bool fullyWithin)
        {
            return Array.Empty<DbElement>();
        }

        public DbElement[] ElementsInElementBox(DbElement element, bool fullyWithin)
        {
            return Array.Empty<DbElement>();
        }

        public bool ElementInBox(DbElement element, LimitsBox limitsBox)
        {
            return false;
        }

        public bool ElementInElementBox(DbElement first, DbElement second)
        {
            return false;
        }
    }
}