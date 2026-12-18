enum VisitOutcome {
  successful('Successful'),
  followUpRequired('Follow-up required'),
  shopClosed('Shop closed'),
  notInterested('Not interested');

  const VisitOutcome(this.label);
  final String label;
}
