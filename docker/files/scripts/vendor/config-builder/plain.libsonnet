// a rule group's name in a file name or ConfigMap key: only letters, digits, '.', '_' and '-';
// anything else (a space, '/') becomes '-', as the scripts loop over unquoted file lists
local fileName(name) = std.join('', [if std.length(std.findSubstr(c, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-')) > 0 then c else '-' for c in std.stringChars(name)]);

{
  grafanaDashboards(mixin, config)::
    {
      [name]: std.manifestJsonEx(mixin.grafanaDashboards[name], '  ')
      for name in std.objectFields(if std.objectHasAll(mixin, 'grafanaDashboards') then mixin.grafanaDashboards else {})
    },
  promRuleGroups(mixin, config)::
    local rules = (if std.objectHasAll(mixin, 'prometheusRules') then mixin.prometheusRules else { groups: [] });
    local alerts = (if std.objectHasAll(mixin, 'prometheusAlerts') then mixin.prometheusAlerts else { groups: [] });
    // one Prometheus rule file per group - a file starts with `groups:`, which is
    // what promtool and pint parse; a bare group is not a rule file
    {
      [config.mixinName + '-' + fileName(group.name) + '.yaml']: std.manifestYamlDoc({ groups: [group] }, indent_array_in_object=true, quote_keys=false)
      for group in rules.groups
    } +
    {
      [config.mixinName + '-' + fileName(group.name) + '.yaml']: std.manifestYamlDoc({ groups: [group] }, indent_array_in_object=true, quote_keys=false)
      for group in alerts.groups
    },
}
