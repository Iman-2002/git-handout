abstract class EntityId {
  final String value;

  const EntityId(this.value);

  /// Override equality operator to compare EntityId instances based on their value
  /// todo_id and user_id for eg. could be equal if they have the same value, but they are different types of entities.
  @override
  bool operator ==(Object other) =>
      runtimeType == other.runtimeType &&
      other is EntityId &&
      value == other.value;

  /// Override hashCode to ensure that different types of entities with the same value get a different hash code
  @override
  int get hashCode => Object.hash(runtimeType, value);
}