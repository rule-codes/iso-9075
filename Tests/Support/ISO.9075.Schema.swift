extension ISO.`9075`.Schema {
    public func ignoring(_ names: Set<Swift.String>) -> Self {
        Self(tables: tables.filter { !names.contains($0.name) })
    }
}
