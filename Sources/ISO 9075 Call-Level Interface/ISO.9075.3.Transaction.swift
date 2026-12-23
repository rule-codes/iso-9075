#if Interface
    extension ISO.`9075`.`3` {
        public enum Transaction: Sendable, Hashable {
            case opened
            case omitted
        }
    }
#endif
