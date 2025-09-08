# -*- coding: utf-8 -*-
#########################################################################
#
# Copyright (C) 2018 OSGeo
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <http://www.gnu.org/licenses/>.
#
#########################################################################
import os
from setuptools import find_packages, setup  # distutils устарел, лучше так

def read(*rnames):
    path = os.path.join(os.path.dirname(__file__), *rnames)
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        # README.md у тебя в корне проекта: ../README.md
        try:
            with open(os.path.join(os.path.dirname(__file__), "..", "README.md"), encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            return ""


setup(
    name="my_geonode",
    version="4.0.0",
    author="",
    author_email="",
    description="my_geonode, based on GeoNode",
    long_description=read("README.md"),
    long_description_content_type="text/markdown",
    classifiers=[
        "Development Status :: 3 - Alpha",
    ],
    license="GPL",
    keywords="my_geonode geonode django",
    url="https://example.com/my_geonode",
    packages=find_packages(),
    include_package_data=True,
)