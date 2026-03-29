using System;

namespace Aveva.Core.Utilities.Messaging
{
    public class PdmsMessage
    {
    }

    public class PdmsError
    {
        public string MessageText()
        {
            return string.Empty;
        }
    }

    public class PdmsException : Exception
    {
        public PdmsError Error { get; } = new PdmsError();

        public PdmsException()
        {
        }

        public PdmsException(string message) : base(message)
        {
        }
    }
}

namespace Aveva.Core.Utilities.Undo
{
    public class UndoTransaction
    {
        public static UndoTransaction GetUndoTransaction()
        {
            return new UndoTransaction();
        }

        public void StartTransaction(string description)
        {
        }

        public void EndTransaction()
        {
        }

        public static void PerformUndo()
        {
        }

        public static void PerformRedo()
        {
        }
    }

    public abstract class UndoSubscriber
    {
        public virtual object GetBeginState()
        {
            return null;
        }

        public virtual object GetEndState()
        {
            return null;
        }

        public virtual void RestoreBeginState(object state)
        {
        }

        public virtual void RestoreEndState(object state)
        {
        }
    }

    public static class UndoCaretaker
    {
        public static void RegisterUndoSubscriber(UndoSubscriber subscriber)
        {
        }

        public static void RemoveUndoSubscriber(UndoSubscriber subscriber)
        {
        }
    }
}

namespace Aveva.Core.Utilities.CommandLine
{
    public static class Command
    {
        public static void Update()
        {
        }
    }
}