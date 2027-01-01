using System.Reflection;

namespace DotNetExtensions.DomainAbstraction.Enumeration
{
    /// <summary>
    /// {{Comment_AbstractEnumeration}}
    /// </summary>
    /// <remarks>
    /// {{Comment_UnmanagedConstraint}}
    /// </remarks>
    public abstract record class AbstractEnumeration<TEnumeration, TValue>
        where TEnumeration : AbstractEnumeration<TEnumeration, TValue>
        where TValue : unmanaged
    {
        private static readonly IEnumerable<TEnumeration> _{{Code_enumerations}} = {{Code_GetEnumerations}}();
        public string Name { get; init; }
        public TValue Value { get; init; }
        protected AbstractEnumeration(TValue value, string name)
        {
            this.Name = name;
            this.Value = value;
            this.{{Code_EnsureValidState}}();
        }
        public static IEnumerable<TEnumeration> GetAll() => _{{Code_enumerations}};
        public static TEnumeration FromValue(TValue value)
            => {{Code_ParseEnumeration}}(value, "{{Message_EnumerationValue}}", {{Code_item}} => {{Code_item}}.Value.Equals(value));
        public static TEnumeration Parse(string name)
            => {{Code_ParseEnumeration}}(name, "{{Message_EnumerationName}}", {{Code_item}} => {{Code_item}}.Name.Equals(name, StringComparison.OrdinalIgnoreCase));
        public static bool TryParse(TValue value, out TEnumeration? result)
            => {{Code_TryFindEnumeration}}({{Code_item}} => {{Code_item}}.Value.Equals(value), out result);
        public static bool TryParse(string name, out TEnumeration? result)
            => {{Code_TryFindEnumeration}}({{Code_item}} => {{Code_item}}.Name.Equals(name, StringComparison.OrdinalIgnoreCase), out result);
        public sealed override string ToString() => this.Name;
        public virtual bool Equals(AbstractEnumeration<TEnumeration, TValue>? other)
            => other != null && other.Value.Equals(this.Value);
        public override int GetHashCode() => this.Value.GetHashCode();
        private static TEnumeration {{Code_ParseEnumeration}}(object {{Code_value}}, string {{Code_description}}, Func<TEnumeration, bool> {{Code_predicate}})
        {
            if (!{{Code_TryFindEnumeration}}({{Code_predicate}}, out var {{Code_result}}))
            {
                throw new ArgumentException($"{{Message_InvalidEnumeration}}", nameof({{Code_value}}));
            }
            return {{Code_result}}!;
        }
        private static bool {{Code_TryFindEnumeration}}(Func<TEnumeration, bool> {{Code_predicate}}, out TEnumeration? {{Code_result}})
        {
            {{Code_result}} = GetAll().FirstOrDefault({{Code_predicate}});
            return {{Code_result}} != null;
        }
        // {{Comment_LazyEnumerations}}
        private static IEnumerable<TEnumeration> {{Code_GetEnumerations}}()
        {
            var {{Code_enumerationType}} = typeof(TEnumeration);
            return {{Code_enumerationType}}
                .GetFields(BindingFlags.Public | BindingFlags.Static | BindingFlags.DeclaredOnly)
                .Where({{Code_information}} => {{Code_enumerationType}}.IsAssignableFrom({{Code_information}}.FieldType))
                .Select({{Code_information}} => {{Code_information}}.GetValue(null))
                .Cast<TEnumeration>();
        }
        /// <summary>
        /// {{Comment_EnsureValidState}}
        /// </summary>
        private void {{Code_EnsureValidState}}()
        {
            if (string.IsNullOrWhiteSpace(this.Name))
            {
                throw new ArgumentNullException(nameof(this.Name));
            }
        }
    }
}
