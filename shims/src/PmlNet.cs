using System;
using System.Collections;

namespace Aveva.Core.PMLNet
{
    [AttributeUsage(AttributeTargets.All, AllowMultiple = false)]
    public sealed class PMLNetCallableAttribute : Attribute
    {
    }

    public static class PMLNetDelegate
    {
        public delegate void PMLNetEventHandler(ArrayList args);
    }
}