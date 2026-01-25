#!/usr/bin/env python3
import sys
import json


def main():
    input_file =  'audit.log'
    output_file = 'audit-extract.json'

    extracted_events = []

    with open(input_file, 'r', encoding='utf-8') as f:
        for line_num, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue

            event = json.loads(line)

            object_ref = event.get('objectRef', {})
            request_object = event.get('requestObject', {})

            # 1. Проверка доступа к secrets
            secrets_check = (object_ref.get('resource') == 'secrets' and
                             event.get('verb') == 'get')

            # 2. Проверка exec подресурса
            exec_check = (object_ref.get('subresource') == 'exec' and
                          event.get('verb') in ['create', 'connect'])

            # 3. Проверка privileged контейнеров в pods
            pods_check = False
            if (object_ref.get('resource') == 'pods' and
                    'spec' in request_object):
                spec = request_object.get('spec', {})
                containers = spec.get('containers', [])
                for container in containers:
                    security_context = container.get('securityContext', {})
                    if security_context.get('privileged', False) is True:
                        pods_check = True
                        break

            # 4. Проверка rolebindings с cluster-admin
            rolebindings_check = False
            if (object_ref.get('resource') == 'rolebindings' and
                    'roleRef' in request_object):
                role_ref = request_object.get('roleRef', {})
                if role_ref.get('name') == 'cluster-admin':
                    rolebindings_check = True

            # 5. Проверка audit-policy в requestURI
            audit_uri_check = 'audit-policy' in event.get('requestURI', '')

            # 6. Проверка audit-policy в имени объекта
            audit_name_check = object_ref.get('name') == 'audit-policy'

            # Если хотя бы одна проверка прошла, добавляем событие
            if (secrets_check or exec_check or pods_check or
                    rolebindings_check or audit_uri_check or audit_name_check):
                extracted_events.append(event)

    # Записываем результаты в файл
    with open(output_file, 'w', encoding='utf-8') as f:
        for event in extracted_events:
            f.write(json.dumps(event, indent=4) + '\n')

    print(f"Извлечено {len(extracted_events)} событий")
    print("Готово")



if __name__ == '__main__':
    main()