; extends
((attribute
  (attribute_name) @_attr
  (quoted_attribute_value (attribute_value) @injection.content))
 (#eq? @_attr "_")
 (#set! injection.language "hyperscript"))

((script_element
  (start_tag
   (attribute
    (attribute_name) @_type
    (quoted_attribute_value (attribute_value) @_val)))
  (raw_text) @injection.content)
 (#eq? @_type "type")
 (#eq? @_val "text/hyperscript")
 (#set! injection.language "hyperscript"))
