using System.Collections;
using System.Collections.Generic;

namespace Newtonsoft.Json.Linq
{
    public enum JTokenType
    {
        Object,
        Array,
        String,
        Integer,
        Float,
        Boolean,
        Null,
    }

    public abstract class JToken
    {
        public abstract JTokenType Type { get; }

        public static JToken Parse(string json)
        {
            return new JObject();
        }

        public virtual T Value<T>()
        {
            return default(T);
        }

        public override string ToString()
        {
            return string.Empty;
        }
    }

    public sealed class JObject : JToken
    {
        public override JTokenType Type => JTokenType.Object;

        public IEnumerable<JProperty> Properties()
        {
            return new JProperty[0];
        }
    }

    public sealed class JArray : JToken, IEnumerable<JToken>
    {
        public override JTokenType Type => JTokenType.Array;

        public int Count => 0;

        public IEnumerator<JToken> GetEnumerator()
        {
            return ((IEnumerable<JToken>)new JToken[0]).GetEnumerator();
        }

        IEnumerator IEnumerable.GetEnumerator()
        {
            return GetEnumerator();
        }
    }

    public sealed class JProperty
    {
        public string Name { get; set; } = string.Empty;

        public JToken Value { get; set; } = new JValue();
    }

    public sealed class JValue : JToken
    {
        public override JTokenType Type => JTokenType.String;

        public override T Value<T>()
        {
            return default(T);
        }
    }
}